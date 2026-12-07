#!/usr/bin/perl -nl

my @letters = ("r", "o", "y", "g", "b", "v");

my $target = $_;
my $match = $target;
$match =~ s/\?/\./g;

my @candidates = ( [ "" ] );
OUTER: for (my $i=1; $i<=length($_); $i++) {
	my @new_cs = ();
	for my $c (@{ $candidates[$i-1] }) {
		for my $l (@letters) {
			push @new_cs, $c . $l;
			my $try = substr(($c . $l) x length($target), 0, length($target));
			print "Trying $c $l -> $try against $match";
			if ($try =~ m/^$match$/) {
				print "Found $try matching $match";
				$total += $i;
				last OUTER;
			}
		}
	}
	@candidates[$i] = \@new_cs;
}

}{
print "Total: $total";
