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

	my $best = 99999;
	my $middle = undef;
	for (keys %dists) {
		my @ls = @{ $dists{$_} };
		my $avg = sum(@ls) / 4;
		my $ssq = sum map { ($_ - $avg) * ($_ - $avg) } @ls;
		print "$ssq is ssq for $_ is at distances ", join(",", @ls);
		if ($ssq < $best) {
			$best = $ssq;
			$middle = $_;
		}
	}
}
