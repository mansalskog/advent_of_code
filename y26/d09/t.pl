#!/usr/bin/perl
use strict; use warnings;

our $LEFT = 0b1000;
our $RIGHT = 0b0100;
our $UP = 0b0010;
our $DOWN = 0b0001;

# [left,right,up,down]
our %conn = (
	"|" => 0b0011,
	"-" => 0b1100,
	"F" => 0b0101,
	"7" => 0b1001,
	"L" => 0b0110,
	"J" => 0b1010,
	"#" => 0b0000,
	"." => 0b1111);

# Turn up into down and left into right
sub flip_conn {
	my ($c) = @_;
	my $l = ($c & 0b1000) >> 3;
	my $r = ($c & 0b0100) >> 2;
	my $u = ($c & 0b0100) >> 1;
	my $d = ($c & 0b0001) >> 0;
	return ($r << 3) | ($l << 2) | ($d << 1) | ($u << 0);
}

# Count number of set bits (of the lowest four)
sub num_set {
	my ($c) = @_;
	my $l = ($c & 0b1000) >> 3;
	my $r = ($c & 0b0100) >> 2;
	my $u = ($c & 0b0010) >> 1;
	my $d = ($c & 0b0001) >> 0;
	return $l + $r + $u + $d;
}

our %score = (
	"|" => 2,
	"-" => 3,
	"F" => 5,
	"7" => 7,
	"L" => 11,
	"J" => 13);

sub read_board {
	my @board = ();
	my $y = 0;
	for (<>) {
		chomp;
		my $x = 0;
		my @row = ();
		for (split //, $_) {
			push @row, $conn{$_};
		}
		push @board, \@row;
	}
	return \@board;
}

sub print_conn {
	my ($c) = @_;
	# ugly loop, does not need performance here
	for my $l (keys %conn) {
		print $l if ($conn{$l} == $c);
	}
	print "." if (num_set($c) == 3); # fallback
}

sub print_board {
	my ($board) = @_;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $c = $row->[$x];
			print_conn($c);
		}
		print "\n";
	}
	print "\n";
}

sub deduce_one {
	my ($board,$x,$y) = @_;

	my $row = $board->[$y];
	my $c = $row->[$x];
	my $tmp;
	# if both left and right are in bounds, and both are set, then we can be
	# sure that this is a "-" tile
	if ($x-1 >= 0 && (num_set($tmp = $row->[$x-1]) <= 2 && $tmp & $RIGHT)) {
		if ($x+1 <= $#$row && (num_set($tmp = $row->[$x+1]) <= 2 && $tmp & $LEFT)) {
			return 0b1100;
		}
	}

	if ($y-1 >= 0 && (num_set($tmp = $board->[$y-1]->[$x]) <= 2 && $tmp & $DOWN)) {
		if ($y+1 <= $#$board && (num_set($tmp = $board->[$y+1]->[$x]) <= 2 && $tmp & $UP)) {
			return 0b0011;
		}
	}

	# if the column to the left is fixed, and its right bit is not set, then unset our left bit
	# also unset our bit if the colum to the left is oob (no connection)
	if ($x-1 < 0 || (num_set($tmp = $row->[$x-1]) <= 2 && !($tmp & $RIGHT))) {
		return $c & ~$LEFT;
	}

	if ($x+1 > $#$row || (num_set($tmp = $row->[$x+1]) <= 2 && !($tmp & $LEFT))) {
		return $c & ~$RIGHT;
	}

	if ($y-1 < 0 || (num_set($tmp = $board->[$y-1]->[$x]) <= 2 && !($tmp & $DOWN))) {
		return $c & ~$UP;
	}

	if ($y+1 > $#$board || (num_set($tmp = $board->[$y+1]->[$x]) <= 2 && !($tmp & $UP))) {
		return $c & ~$DOWN;
	}

	return $c;
}

# We want all positions to match, so if x,y has its "down" bit set then x,y+1
# should have its "up" bit set, and if x,y has its "right" bit unset, then
# x+1,y should have its "left" bit unset. We can only try to fulfil constraints
# by "removing" bits, so only cells with four or three connections can be
# modified, as cells with two or zero connections are "locked in". Cells can't
# get zero connections, only those that are initially "#" have zero.
sub deduce {
	my ($board) = @_;
	my $n = 0;
	for (my $y=0; $y <= $#$board; $y++) {
		my $row = $board->[$y];
		for (my $x=0; $x <= $#$row; $x++) {
			my $c = $row->[$x];
			next if num_set($c) <= 2;
			$c = deduce_one($board,$x,$y);
			if ($row->[$x] != $c) {
				print "Changing $x,$y from ", $row->[$x], " to $c\n";
				$row->[$x] = $c;
				$n++;
			}
		}
	}
	return $n;
}

my $board = read_board();
my $n;
do {
	print_board($board);
	$n = deduce($board);
	print "Found $n new\n";
} while ($n);
