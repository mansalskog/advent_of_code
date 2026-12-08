#!/usr/bin/perl

$_=<>;chomp;
my @F=split/: /;
my $seed=$F[1];

$_=<>;chomp;
@F=split/: /;
my $start=$F[1];

$_=<>;chomp;
@F=split/: /;
my $length=$F[1];

my $j=1;
while (length($seed) < $start+$length) {
	my $ext = reverse substr($seed, $j-1, $j);
  print "Current: $seed, extending: $ext\n";
	$seed .= $ext;
	$j++;
}

print substr($seed, $start-1, $length);
