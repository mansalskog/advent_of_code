#!/usr/bin/perl
use strict; use warnings;

sub printmatrix {
	my ($vars, $matrix) = @_;
	print join(" ", map { sprintf("%6s %6s", $_, $_) } @{$vars}), "\n";
	for my $r (@{$matrix}) {
		my @row = @{$r};
		print join(" ", map { sprintf("%6d", $_) } @row), "\n";
	}
}

sub firstnonzero {
	my $row = $_[0];
	my $i = 0;
	# remember to skip the last column
	for ($i=0; $i<=$#$row-1; $i++) {
		if ($row->[$i] != 0) {
			last;
		}
	}
	return $i;
}

sub lastnonzero {
	my $row = $_[0];
	my $i = 0;
	for ($i=$#$row-1; $i>=0; $i--) {
		if ($row->[$i] != 0) {
			last;
		}
	}
	return $i;
}

sub sortrows {
	my @matrix = @_;
	return sort { firstnonzero($a) <=> firstnonzero($b) } @matrix;
}

my $needle = shift @ARGV;
my @all_eqn = <>;

# Find all relevant equations

my %has_var = ($needle => 1);
my @eqns = ();

my @rest = @all_eqn;
while (1) {
	my @curr = @rest;
	@rest = ();
	my $found = 0;
	ONE_EQN: while (@curr) {
		my $e = shift @curr;
		chomp $e;
		for my $v (keys %has_var) {
			my @vs = ($e =~ m/([A-Z]+)/g);
			if (grep { $_ eq $v } @vs) {
				push @eqns, $e;
				$has_var{$_} = 1 for (@vs);
				# print "Found equation $e with variables ", join(",", @vs), "\n";
				$found++;
				next ONE_EQN;
			}
		}
		# Wasn't found, keep it for next round
		push @rest, $e;
	}
	if (!$found) {
		last;
	}
}

my @vars = sort keys %has_var;

print "Have ", $#vars+1, " variables in ", $#eqns+1, " equations\n";

# Build the matrix

my %var_idx = ();
for (my $i=0; $i<=$#vars; $i++) {
	$var_idx{$vars[$i]} = 2*$i;
}

my $width = ($#vars+1) * 2 + 1;

my @matrix = ();
for my $e (@eqns) {
	if (my ($a,$x,$y) = $e =~ m/([A-Z]+) is at ([0-9]+),([0-9]+)/) {
		# a_x - x = 0
		my @row1 = (0) x $width;
		$row1[$var_idx{$a}] = 1;
		$row1[$width-1] = -$x;
		push @matrix, \@row1;
		# a_y - y = 0
		my @row2 = (0) x $width;
		$row2[$var_idx{$a}+1] = 1;
		$row2[$width-1] = -$y;
		push @matrix, \@row2;
	} elsif (my ($a,$dx,$dy,$b) = $e =~ m/([A-Z]+) is ([+-]?[0-9]+),([+-]?[0-9]+) from ([A-Z]+)/) {
		# a_x - dx - b_x = 0
		my @row1 = (0) x $width;
		$row1[$var_idx{$a}] = 1;
		$row1[$var_idx{$b}] = -1;
		$row1[$width-1] = -$dx;
		push @matrix, \@row1;
		# a_y - dy - b_y = 0
		my @row2 = (0) x $width;
		$row2[$var_idx{$a}+1] = 1;
		$row2[$var_idx{$b}+1] = -1;
		$row2[$width-1] = -$dy;
		push @matrix, \@row2;
	} elsif (my ($a, $b, $c) = $e =~ m/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
		# 2*a_x - b_x - c_x = 0
		my @row1 = (0) x $width;
		$row1[$var_idx{$a}] = 2;
		$row1[$var_idx{$b}] = -1;
		$row1[$var_idx{$c}] = -1;
		push @matrix, \@row1;
		# 2*a_y - b_y - c_y = 0
		my @row2 = (0) x $width;
		$row2[$var_idx{$a}+1] = 2;
		$row2[$var_idx{$b}+1] = -1;
		$row2[$var_idx{$c}+1] = -1;
		push @matrix, \@row2;
	}
}

# printmatrix(\@vars, \@matrix);

# Gauss-Jordan elimination
@matrix = sortrows @matrix;
OUTER: for (my $i = 0; $i < $width-1; $i++) { # columns to eliminate
	# printmatrix(\@vars, \@matrix);
	my $base = 0;
	while (firstnonzero($matrix[$base]) != $i) {
		$base++;
		if ($base > $#matrix) {
			print "Has no row with its pivot element in column $i, skipping that column\n";
			next OUTER;
		}
	}

	# First turn the row into starting with a 1
	my $base_fac = 1 / $matrix[$base]->[$i];
	print "Eliminating column $i using row $base wich has $base_fac\n";
	for (my $j = 0; $j < $width; $j++) {
		$matrix[$base]->[$j] *= $base_fac;
	}

	for (my $elim = 0; $elim <= $#matrix; $elim++) {
		next if ($elim == $base);
		my $factor = $matrix[$elim]->[$i] / $matrix[$base]->[$i];
		if ($factor) {
			# print "base $base has element ", $matrix[$base]->[$i], " and elimiated $elim has element ", $matrix[$elim]->[$i], " giving $factor\n";
			for (my $j = 0; $j < $width; $j++) {
				$matrix[$elim]->[$j] -= $factor * $matrix[$base]->[$j];
			}
		}
	}
}
@matrix = sortrows @matrix;
printmatrix(\@vars, \@matrix);

# Read out the variables
my $solved = 0;
for (my $i=0; $i <= $#matrix; $i++) {
	my $fnz;
	if (($fnz = firstnonzero($matrix[$i])) == lastnonzero($matrix[$i])) {
		my $v = $vars[int($fnz / 2)] . (($fnz % 2) ? " (Y)" : " (X)");
		print "Solved $v = ", $matrix[$i]->[$width-1] / -$matrix[$i]->[$fnz], "\n";
		$solved++;
	}
}
print "Solved $solved out of ", 2*($#vars+1), "\n";
