use strict;
use warnings;

use Test::More;
use Test::Exception;
use URI;
use File::Path 'make_path';
use File::Temp 'tempdir';
use Git::Repository;
use File::Find::Rule;

use_ok('PerlDiver::Repo') or BAIL_OUT('Nope');

ok(my $repo = PerlDiver::Repo->new(uri => URI->new('https://github.com/davorg/app-perldiver')),
   'Got an object');
isa_ok($repo, 'PerlDiver::Repo');

is($repo->owner, 'davorg',        'Correct owner');
is($repo->name,  'app-perldiver', 'Correct name');

ok($repo = PerlDiver::Repo->new(uri => 'https://github.com/davorg/app-perldiver'),
   'Got an object');
isa_ok($repo, 'PerlDiver::Repo');

# Tests for the clone method
my $tempdir = tempdir(CLEANUP => 1);
my $source = "$tempdir/test/repo";
make_path($source);
Git::Repository->run(init => $source);
open my $fh, '>', "$source/Example.pm" or die $!;
print {$fh} "package Example;\n1;\n";
close $fh or die $!;
Git::Repository->run('-C', $source, add => 'Example.pm');
Git::Repository->run('-C', $source, '-c', 'user.name=Test', '-c', 'user.email=test@example.com',
                     commit => '-m', 'Initial commit');
$repo = PerlDiver::Repo->new(uri => "file://$source", start_dir => "$tempdir/clone");
lives_ok { $repo->clone } 'clone method executes without error';

# Tests for the files method
my $files = $repo->files;
isa_ok($files, 'ARRAY', 'files method returns an array reference');
is_deeply($files, ['Example.pm'], 'files method finds Perl files in the clone');

# Tests for the unclone method
lives_ok { $repo->unclone } 'unclone method executes without error';
ok(!-e "$tempdir/clone", 'unclone removes the clone');

done_testing;
