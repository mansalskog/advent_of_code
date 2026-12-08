#!/usr/bin/perl -l

sub findch {
	my ($k, $s) = @_;
	if ($k < length($s)) {
		my $c = substr($s, $k, 1);
		print "$k is just ", $c;
		return $c;
	}

	my $mplusj = $k - length($s);
	my $i = int(sqrt(0.25 + 2 * $mplusj) - 0.5);
	my $m = $i * ($i + 1) / 2;
	my $j = $mplusj - $m;

	my $from = 2 * $i - $j;
	print "$mplusj = $m + $j gives i=$i and j=$j";
	print "$k comes from $from";
	return findch($from, $s);
}

$_=<>;chomp;
my @F=split/: /;
my $seed=$F[1];

$_=<>;chomp;
@F=split/: /;
my $start=$F[1];

$_=<>;chomp;
@F=split/: /;
my $length=$F[1];

$start += 100000000000000;

my $l = length($seed);

if (1) {
	my $res = "";
	for (my $k = $start-1; $k < $start-1+$length; $k++) {
		$res .= findch($k, $seed);
	}
	print "Result: $res";
}

if (0) {
	my $test = "";
	for (my $i = 0; $i < 60; $i++) {
		$test .= findch($i, $seed);
	}
	print "Got chars: $test";

	my $test2 = $seed;
	for (my $j = 1; $j < 20; $j++) {
		my $ext = reverse substr($test2, $j-1, $j);
		$test2 .= $ext;
	}
	print "Has chars: $test2";
	print "Result: ", substr($test2, $start-1, $length);
}

if (0) {
	for (my $i = 0; $i < 10; $i++) {
		my $m = $i * ($i + 1) / 2;
		my $n = ($i + 1) * ($i + 2) / 2;
		for (my $j = 0; $j < $n - $m; $j++) {
			my $k = $i + $m - $j;
			findch($m + $j, $seed);
			# print "$m gives $i and $n";
			my $part = substr($seed, $k, 1);
			# print $l + $j, " comes from $k: ", $part;
		}
	}
}
