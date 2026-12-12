#!/usr/bin/perl
use strict; use warnings;

sub finished {
	my ($grid, $curr) = @_;
	for my $p (split /;/, $curr) {
		return 0 if (!exists $grid->{$p} || $grid->{$p} ne "S");
	}
	return 1; # all position pointed at a "S"
}

sub neighbor {
	my ($grid, $curr) = @_;
	my @nbs = ();
	my @moves = ([1,0],[0,1],[-1,0],[0,-1]);
	for my $delta (@moves) {
		my ($dx,$dy) = @{$delta};
		# print "trying move $dx,$dy\n";
		my @nb = ();
		for my $p (split /;/, $curr) {
			my ($x,$y) = split /,/, $p;
			my $np = ($x+$dx) . "," . ($y+$dy);
			if (exists $grid->{$np} && $grid->{$np} ne "#") {
				# Can move this to here
				# print "Can move to $np\n";
				push @nb, $np;
			} else {
				# Cannot move, stay
				# print "Can not move to $np\n";
				push @nb, $p;
			}
		}
		my $next = join(";", @nb);
		if ($next ne $curr) {
			push @nbs, $next;
		}
	}
	# print "Returning neighbors ", $#nbs+1, "\n";
	return @nbs;
}

# Simultaneously search all paths from all starts, until all positions are at
# the "S" tiles. Assumes all paths are non-overlapping. $starts is a list like
# x0,y0;x1,y1;x2,y2
sub solve_mult {
	my ($grid, $starts) = @_;
	my @front = ($starts);
	my %dist = ($starts => 0);
	my $curr;
	my $proc = 0;
	while (@front) {
		$curr = shift @front;
		print "Processed $proc, current frontier has ", $#front+1, "\n";
		# print "We are at $curr\n";
		last if finished($grid, $curr);
		for my $next (neighbor($grid, $curr)) {
			$proc++;
			print "$next is ";
			if (exists $dist{$next}) {
				print "already visited\n";
				next;
			}
			$dist{$next} = $dist{$curr} + 1;
			print "at distance $dist{$next}\n";
			push @front, $next;
		}
	}
	# print "finished at $curr\n";
	if (finished($grid, $curr)) {
		# print "Found the end at $curr with distance ", $dist{$curr}, "\n";
		return $dist{$curr};
	}
	die "Couldn't find the end for $starts\n";
}

# Simultaneously search all three
sub solve_sim {
	my ($grid) = @_;
	my ($w,$h) = grid_dims($grid);
	my @starts = ();
	for (my $y = 0; $y < $h; $y++) {
		for (my $x = 0; $x < $w; $x++) {
			if (exists $grid->{"$x,$y"} && $grid->{"$x,$y"} eq "@") {
				push @starts, "$x,$y";
			}
		}
	}
	return solve_mult($grid, join ";", @starts);
}

sub neighbors {
	my ($curr) = @_;
	my ($x,$y) = split /,/, $curr;
	return (($x+1) . ",$y", "$x," . ($y+1), ($x-1) . ",$y", "$x," . ($y-1));
}

# Find the minimum distance from an "@" to a "S"
sub solve_path {
	my ($grid, $x0, $y0) = @_;
	my @front = ("$x0,$y0");
	my %dist = ("$x0,$y0" => 0);
	my $curr;
	while (@front) {
		$curr = shift @front;
		# print "We are att $curr\n";
		if ($grid->{$curr} eq "S") {
			last;
		}
		for my $next (neighbors $curr) {
			# print "$next is ";
			if (exists $dist{$next}) {
				# print "already visited\n";
				next;
			}
			if (!exists $grid->{$next} || $grid->{$next} eq "#") {
				# print "oob\n";
				next;
			}
			$dist{$next} = $dist{$curr} + 1;
			# print "Moving to $next\n";
			push @front, $next;
		}
	}
	if ($grid->{$curr} eq "S") {
		# print "Found the end at $curr with distance ", $dist{$curr}, "\n";
		return $dist{$curr};
	}
	die "Couldn't find the end for $x0,$y0\n";
}

sub solve_all {
	my ($grid) = @_;
	my ($w,$h) = grid_dims($grid);
	my $n = 0;
	for (my $y = 0; $y < $h; $y++) {
		for (my $x = 0; $x < $w; $x++) {
			if (exists $grid->{"$x,$y"} && $grid->{"$x,$y"} eq "@") {
				my $l = solve_path($grid,$x,$y);
				$n += $l;
			}
		}
	}
	return $n;
}

sub grid_dims {
	my ($grid) = @_;
	my @s = sort { 
		my ($ax,$ay) = split(/,/, $a);
		my ($bx,$by) = split(/,/, $b);
		return $ax * $ay <=> $bx * $by;
	} keys %{$grid};
	my ($w,$h) = split(/,/, $s[-1]);
	return ($w+1,$h+1);
}

sub print_grid {
	my ($grid) = @_;
	my ($w,$h) = grid_dims($grid);
	print "size: $w,$h\n";
	for (my $y = 0; $y < $h; $y++) {
		for (my $x = 0; $x < $w; $x++) {
			if (exists $grid->{"$x,$y"}) {
				print $grid->{"$x,$y"};
			}
		}
		print "\n";
	}
	print "\n";
}

my @grids = ();
OUTER: while (1) {
	my %grid = ();
	push @grids, \%grid;
	my $y = 0;
	my $l;
	while ($l = <>) {
		chomp $l;
		next OUTER if $l eq "";
		my $x = 0;
		for my $t (split //, $l) {
			$grid{"$x,$y"} = $t;
			$x++;
		}
		$y++;
	}
	last OUTER;
}
my $p1 = 1;
my $p2 = 1;
for my $g (@grids) {
	my $s1 = solve_all($g);
	print "score part 1: $s1\n";
	$p1 *= $s1;

	my $s2 = solve_sim($g);
	print "score part 2: $s2\n";
	$p2 *= $s2;
}
print "Product part 1: $p1\n";
print "Product part 2: $p2\n";

