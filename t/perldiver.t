use strict;
use warnings;

use Test::More;
use Test::Exception;
use FindBin '$RealBin';
use File::Temp 'tempdir';
use lib "$RealBin";
use MockAuthClient;
use PerlDiver::App;

my $repo_uri = 'https://github.com/test/test';
my $token = 'test_token';
my $schema = PerlDiver::Schema->connect('dbi:SQLite:dbname=:memory:', '', '');
my $sql = do {
    open my $fh, '<', 'db/perldiver.sql' or die $!;
    local $/;
    <$fh>;
};
$schema->storage->dbh->do($_) for grep /\S/, split /;/, $sql;
my $db_repo = $schema->resultset('Repo')->create({
    owner => 'test',
    name => 'test',
    uri => $repo_uri,
});
my $output_dir = tempdir(CLEANUP => 1);

dies_ok { PerlDiver::App->new() } 'Dies without required parameters';

my $diver;

lives_ok {
    $diver = PerlDiver::App->new(
        repo => $repo_uri,
        key => 'testkey',
        token => $token,
        schema => $schema,
        tt_config => { INCLUDE_PATH => ['src'], OUTPUT_PATH => $output_dir },
        auth_client => PerlDiver::AuthClient->new( ua => MockAuthClient->new ),
    );
} 'Lives with required parameters';

isa_ok($diver, 'PerlDiver::App');

can_ok($diver, qw(run gather render));

# Tests for the run method
{
    no warnings 'redefine';
    local *PerlDiver::Repo::clone = sub {};
    local *PerlDiver::Repo::unclone = sub {};
    local *PerlDiver::Repo::files = sub { ['example.pm'] };
    lives_ok { $diver->run } 'run method executes without error'
      or BAIL_OUT('run method failed');
}
ok(-f "$output_dir/index.html", 'run renders output');

# Tests for the gather method
my $run = $db_repo->add_to_runs({});
{
    no warnings 'redefine';
    local *PerlDiver::Repo::files = sub { ['example.pm'] };
    lives_ok { $diver->gather($run) } 'gather method executes without error';
}
is($run->run_files->count, 1, 'gather records files');

# Tests for the render method
lives_ok { $diver->render($run) } 'render method executes without error';

done_testing;
