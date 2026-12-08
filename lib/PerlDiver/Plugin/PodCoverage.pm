package PerlDiver::Plugin::PodCoverage;

use strict;
use warnings;
use 5.034000;

use Moose;
use Pod::Coverage;

has name => (
  is => 'ro',
  isa => 'Str',
  default => 'PodCoverage',
);

with 'PerlDiver::Role::Plugin';

sub gather {
  my $self = shift;
  my ($run) = @_;
    
  return {
    name => 'PodCoverage',
    value => $self->pod_coverage($run),
  };
}

sub render {
  my $self = shift;
  my ($run) = @_;

  my $data = $self->json->decode($run->data);

  return $data->{$self->name}{value};
}

sub all_data {
  my $self = shift;
  my ($repo) = @_;

  my @data;

  for ($repo->runs) {
    push @data, {
      date => $_->date,
      value => $self->render($_),
    };
  }

  return \@data;
}

sub pod_coverage {
  my $self = shift;
  my ($run) = @_;

  my $data;

  for my $file ($run->run_files) {
    #my $pod = $file->pod_coverage;
    #my $total = $file->pod_coverage_total;
    #my $covered = $file->pod_coverage_covered;

    #say $file->path, ' : ', $pod, ' : ', $total, ' : ', $covered;
  }
}

sub chart_options {
  return {
    y => {
      min => 0,
      max => 100,
    }
  }
}

1;
