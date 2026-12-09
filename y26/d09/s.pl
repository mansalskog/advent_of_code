#!/usr/bin/perl

use strict; use warnings;

sub tile {
	my ($board, $x, $y) = @_;
	return "#" if ($y < 0 || $y > $#$board);
	my $row = $board->[$y];
	return "#" if ($x < 0 || $x > $#$row);
	return $row->[$x];
}

sub up {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x, $y-1);
	return "B" if ($t =~ m/[#JL-]/); # blocked
	return "C" if ($t =~ m/[F|7]/); # connecting
	return "N"; # none
}

sub down {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x, $y+1);
	return "B" if ($t =~ m/[#7F-]/);
	return "C" if ($t =~ m/[J|L]/);
	return "N";
}

sub left {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x-1, $y);
	return "B" if ($t =~ m/[#7J|]/);
	return "C" if ($t =~ m/[-FL]/);
	return "N";
}

sub right {
	my ($board, $x, $y) = @_;
	my $t = tile($board, $x+1, $y);
	return "B" if ($t =~ m/[#FL|]/);
	return "C" if ($t =~ m/[-J7]/);
	return "N";
}

# Find all points that can be deduced immediately from the current board, and
# repair them
sub repair {
	my ($board) = @_;
	my $n = 0;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			next if ($row->[$x] ne ".");
			my @a=($board,$x,$y);
			my $c;
			if (left(@a) eq "B" && up(@a) eq "B") {
				$c = "F";
			} elsif (right(@a) eq "C" && down(@a) eq "C") {
				$c = "F";
			} elsif (left(@a) eq "B" && down(@a) eq "B") {
				$c = "L";
			} elsif (right(@a) eq "C" && up(@a) eq "C") {
				$c = "L";
			} elsif (right(@a) eq "B" && up(@a) eq "B") {
				$c = "7";
			} elsif (left(@a) eq "C" && down(@a) eq "C") {
				$c = "7";
			} elsif (right(@a) eq "B" && down(@a) eq "B") {
				$c = "J";
			} elsif (left(@a) eq "C" && up(@a) eq "C") {
				$c = "J";
			} elsif (left(@a) eq "C" && right(@a) eq "C") {
				$c = "-";
			} elsif (up(@a) eq "B" && down(@a) eq "B") {
				$c = "-";
			} elsif (up(@a) eq "C" && down(@a) eq "C") {
				$c = "|";
			} elsif (left(@a) eq "B" && right(@a) eq "B") {
				$c = "|";
			}
			if ($c) {
				$row->[$x] = $c;
				$n++;
			}
		}
	}
	return $n;
}

# Construct a graph of all connections
sub constr_graph {
	my ($board) = @_;
	my %g = ();
	# Construct from the board
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $c = $row->[$x];
			my %n = ();
			if ($c eq "#") {
				$g{$x,$y} = [];
			} elsif ($c eq ".") {
				# "Open" nodes can be connected to any, the problem is about removing
				# connections until they have only two
				$n{$x-1,$y} = 1;
				$n{$x+1,$y} = 1;
				$n{$x,$y-1} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "-") {
				$n{$x-1,$y} = 1;
				$n{$x+1,$y} = 1;
			} elsif ($c eq "|") {
				$n{$x,$y-1} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "F") {
				$n{$x+1,$y} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "7") {
				$n{$x-1,$y} = 1;
				$n{$x,$y+1} = 1;
			} elsif ($c eq "L") {
				$n{$x+1,$y} = 1;
				$n{$x,$y-1} = 1;
			} elsif ($c eq "J") {
				$n{$x-1,$y} = 1;
				$n{$x,$y-1} = 1;
			}
			$g{$x,$y} = \%n;
		}
	}
	return \%g;
}

sub reduce_graph {
	my ($g) = @_;
	# Derive limits on connections from the neighbors
	# This also removes any connections to "out of bounds"
	my $del = 0;
	for my $node (keys %{$g}) {
		my ($x, $y) = split /$;/, $node;
		my %n = %{$g->{$x,$y}};
		for my $other (keys %n) {
			my ($ox, $oy) = split /$;/, $other;
			if (!exists $g->{$ox,$oy} || !$g->{$ox,$oy}->{$x,$y}) {
				print "$x,$y is connected to $ox,$oy, but not the reverse\n";
				delete $g->{$x,$y}->{$ox,$oy};
				$del++;
			}
		}
	}
	return $del;
}

sub count_undec {
	my ($g) = @_;
	# Count number of undecided nodes
	my $undec = 0;
	my $nodes = 0;
	for my $node (keys %{$g}) {
		my ($x, $y) = split /$;/, $node;
		my %n = %{$g->{$x,$y}};
		# print "$x,$y is connected to ", scalar(keys %n), "\n";
		if (scalar(keys %n) > 2) {
			$undec++;
		}
		$nodes++;
	}
	# print "Grapgh contains $undec undecided nodes out of $nodes\n";
	return $nodes;
}

our %times = (
	"|" => 2,
	"-" => 3,
	"F" => 5,
	"7" => 7,
	"L" => 11,
	"J" => 13);

sub score {
	my ($board) = @_;
	my $score = 0;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $t = $times{$row->[$x]};
			if ($t) {
				$score += $t * (1 + $y + 1000 * $x);
			}
		}
	}
	return $score;
}

sub print_board {
	my ($board) = @_;
	for my $row (@{ $board }) {
		print join("", @{ $row }), "\n";
	}
	print "\n";
}

my @board=();
$board[$#board+1] = do {chomp; [split(//)]} while(<>);

do {
	print_board(\@board);
} while (repair(\@board));
print "Score: ", score(\@board), "\n";

my $g = constr_graph(\@board);
print "Removed ", reduce_graph($g), " connections from the graph\n";
print "Removed ", reduce_graph($g), " connections from the graph\n";
print "Removed ", reduce_graph($g), " connections from the graph\n";
print "The graph contains ", count_undec($g), " undecided nodes\n";
