package MockAuthClient;

use strict;
use warnings;

use Test::LWP::UserAgent;
use HTTP::Response;

sub new {
  # We're about to start testing actual HTTP requests, so we set
  # up a Test::LWP::UserAgent instance and create a PerlDiver::AuthClient
  # object that uses it

  my $ua = Test::LWP::UserAgent->new;

  my $root_response = HTTP::Response->new(
    200, 'OK', [ 'Content-Type' => 'application/json' ],
    '{"version":"0.1","status":"ok","code":200}'
  );

  my $auth_good_response = HTTP::Response->new(
    200, 'OK', [ 'Content-Type' => 'application/json' ],
    '{"status":"ok","user":"Dave Cross","token":"test token","code":200}'
  );

  my $auth_err_response = HTTP::Response->new(
    400, 'ERROR', [ 'Content-Type' => 'application/json' ],
    '{"status":"error","message":"No key provided","code":400}'
  );

  my $check_auth_response = HTTP::Response->new(
    200, 'OK', [ 'Content-Type' => 'application/json' ],
    '{"status":"ok","authorised":1,"code":200}'
  );

  $ua->map_response(
    qr[/$] => $root_response
  );
  $ua->map_response(
    qr[/auth/test/test\?key=testkey$] => $auth_good_response,
  );
  $ua->map_response(
    qr[/auth/test/test\?key=$] => $auth_err_response,
  );

  $ua->map_response(
    qr[/check/test/test\?token=test_token$] => $check_auth_response,
  );

  return $ua;
}

1;