use Test::More;
use Test::Exception;
use DBI;

use_ok('PerlDiver::Schema');

my $config = PerlDiver::Config->new(database => ':memory:', type => 'SQLite', user => '', pass => '');
my $schema = PerlDiver::Schema->get_schema($config);
isa_ok($schema, 'PerlDiver::Schema');

my $dbh = $schema->storage->dbh;
isa_ok($dbh, 'DBI::db');

my $sql = do {
    open my $fh, '<', 'db/perldiver.sql' or die $!;
    local $/;
    <$fh>;
};

$dbh->do($_) for grep /\S/, split /;/, $sql;

my $tables = $dbh->selectcol_arrayref('SELECT name FROM sqlite_master WHERE type="table"');
my @expected_tables = qw(repo file run run_file);
is_deeply([sort @$tables], [sort @expected_tables], 'Correct tables in database');

done_testing;
