#!/usr/bin/perl -nl

my @letters = ("r", "o", "y", "g", "b", "v");

my $target = $_;
my $match = $target;
$match =~ s/\?/\./g;

OUTER: for (my $i=1; $i<=length($target); $i++) {
	my @candidate = ("?") x $i;
	print "Trying length $i against $target with ", join("", @candidate);
	for (my $j=0; $j<length($target); $j++) {
		my $k = $j % $i;
		my $c = substr($target, $j, 1);
		next if ($c eq "?");
		if ($candidate[$k] eq "?") {
			print "Set cand $k to $c";
			$candidate[$k] = $c;
		} elsif (!($candidate[$k] eq $c)) {
			print "Failed on char $j";
			# failed
			next OUTER;
		}
	}
	print "Found ", join("", @candidate), " with length $i";
	$total += $i;
	last OUTER;
}


}{
print "Total: $total";
