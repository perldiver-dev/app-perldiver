use strict;
use warnings;

use Test::More;
use Test::Exception;
use PerlDiver::Plugin::CountFiles;

my $plugin = PerlDiver::Plugin::CountFiles->new;
package MockRepo {
  sub new { return bless {}, shift }
  sub runs {
    return (
      MockRun->new({
        date => '2023-01-01',
        run_files => {
          count => sub { return 5; }
        }
      }),
      MockRun->new({
        date => '2023-01-02',
        run_files => {
          count => sub { return 10; }
        }
      }),
    )
  }
}

package MockRun {
  sub new { return bless { stuff => pop }, shift }
  sub date { return $_[0]->{stuff}{date} };
  sub run_files {
    return MockRunFiles->new($_[0]->{stuff}{count});
  }
  sub data {
    return '{"CountFiles" : { "name" :"CountFiles", "value" : 5 } }';
  }
}

package MockRunFiles {
  sub new { return bless { count => pop }, shift }
  sub count { return $_[0]->{count} }
}

isa_ok($plugin, 'PerlDiver::Plugin::CountFiles');

can_ok($plugin, qw(gather render data plot));

# Tests for the gather method
my $run = MockRun->new({ count => 5});

my $gather_result = $plugin->gather($run);
is($gather_result->{name}, 'CountFiles', 'gather method returns correct name');
is($gather_result->{value}, 5, 'gather method returns correct value');

# Tests for the render method
my $render_result = $plugin->render($run);
is($render_result, 5, 'render method returns correct value');

# Tests for the data method
my $repo = MockRepo->new;

my $data_result = $plugin->data($repo);
is_deeply($data_result, [
    { date => '2023-01-01', value => 5 },
    { date => '2023-01-02', value => 10 }
], 'data method returns correct values');

# Tests for the plot method
my $repo_plot = {
    runs => [
        {
            date => '2023-01-01',
            run_files => {
                count => sub { return 5; }
            }
        },
        {
            date => '2023-01-02',
            run_files => {
                count => sub { return 10; }
            }
        }
    ]
};
my $plot_output;
{
    local *STDOUT;
    open STDOUT, '>', \$plot_output;
    $plugin->plot($repo_plot);
}
like($plot_output, qr/2023-01-01 : 5/, 'plot method outputs correct value for first run');
like($plot_output, qr/2023-01-02 : 10/, 'plot method outputs correct value for second run');

done_testing;
