#!/usr/bin/perl -nlF-

use strict; use warnings;

use List::Util qw(sum);

our %c;
BEGIN {%c = ();}

# print "mapping from ", $F[0];
for (split(/,/, $F[1])) {
	# print "mapping to $_";
	push @{ $c{$_} }, $F[0];
	push @{ $c{$F[0]} }, $_;
}

END {
	my %dists = ();
	for (sort keys %c) {
		my @to = @{ $c{$_} };
		if ($#to+1 == 2) {
			print "$_ is a corner";
			my $corner = $_;

			my @front = ($corner);
			my %dist = ($corner => 0);
			my %visit = ();
			while (@front) {
				my $curr = shift @front;
				for my $nxt (@{ $c{$curr} }) {
					next if exists $dist{$nxt};
					$dist{$nxt} = $dist{$curr} + 1;
					# print "setting distance to [$nxt] from [$curr] to $dist{$nxt}";
					push @front, $nxt;
				}
			}

			for (keys %dist) {
				my $l = $dist{$_};
				# print "$_ is at distance $l from $corner";
				push @{ $dists{$_} }, $l;
			}
		}
	}

	# Ugly lazy duplication
	my %dists2 = ();
	for (1, 2, 3) {
		my $start = $_;
		print "searching distances from $start";

		my @front = ($start);
		my %dist = ($start => 0);
		my %visit = ();
		while (@front) {
			my $curr = shift @front;
			for my $nxt (@{ $c{$curr} }) {
				next if exists $dist{$nxt};
				$dist{$nxt} = $dist{$curr} + 1;
				push @front, $nxt;
			}
		}

		for (keys %dist) {
			my $l = $dist{$_};
			push @{ $dists2{$_} }, $l;
		}
	}

	for (keys %dists) {
		my @ls = @{ $dists{$_} };
		if ($ls[0] == $ls[1] && $ls[1] == $ls[2] && $ls[2] == $ls[3]) {
			print "The middle light is $_";
		}
	}

	my @ds = @{$dists2{2026}};
	# my @ds = @{$dists2{7}}; # TESTING
	print "Distances to 2026 are ", join(", ", @ds);
	# The light with ID 1 goes at coordinates 47,30.
	# The light with ID 2 goes at coordinates 29,59.
	# The light with ID 3 goes at coordinates 56,35.
	
	# Could be solved analytically but let's just try brute forcing it
	for (my $x = 0; $x <= 1000; $x++) {
		for (my $y = 0; $y <= 1000; $y++) {
			if (abs($x-47) + abs($y-30) == $ds[0]) {
			if (abs($x-29) + abs($y-59) == $ds[1]) {
			if (abs($x-56) + abs($y-35) == $ds[2]) {
				# if (abs($x-11) + abs($y-20) == $ds[0]) { #TESTING
				# if (abs($x-10) + abs($y-22) == $ds[1]) { #TESTING
				# if (abs($x-12) + abs($y-20) == $ds[2]) { #TESTING
						print "Found it at $x,$y!!!";
					}
				}
			}
		}
	}
}
