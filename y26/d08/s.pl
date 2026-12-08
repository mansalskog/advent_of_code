#!/usr/bin/perl -l

sub findch {
	my ($idx, $src) = @_;
	if ($idx < length($src)) {
		my $c = substr($src, $idx, 1);
		print "Returning char $c";
		return $c;
	}
	$j = $idx - length($src);
	if ($j == 0) {
		return findch(0, $src);
	}
	# Triangular numbers: j = n*(n+1)/2 <=> 0 = n^2+n-2*j = (n + 1/2)^2 - 1/4 - 2*j <=> n = sqrt(1/4 + 2*j) - 1/2
	my $n = int(sqrt(0.25 + 2 * $j) - 0.5) - 1;
	my $offset = $j - $n * ($n + 1) / 2 - 1;
	print "Index $idx should come from $n + $offset";
	findch($n + $offset, $src);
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

my $curr = $seed;

my $j=1;
while (length($curr) < $start+$length) {
	my $ext = reverse substr($curr, $j-1, $j);
	print "Index ", length($curr), " gets ", $j-1, " to ", $j-1+$j;
	my $n = $j-1;
	print "L + n(n+1)/2 = ", length($seed) + $n * ($n + 1) / 2;
	print "Current: $curr, extending: $ext\n";
	$curr .= $ext;
	$j++;
}

print substr($curr, $start-1, $length);

my $test = "";
for (my $i=5; $i<=10; $i++) {
	$test .= findch($i, $seed);
}
print $test;
print substr($curr, 5, 10-5);
