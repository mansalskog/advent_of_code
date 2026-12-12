#!/usr/bin/perl
use strict; use warnings;

sub e_cond {
	my ($d, $cmp, $e, $acc) = @_;
	if (!$cmp) {
		# print "Checking: if true\n";
		return 1;
	}
	# print "Checking: if $d $cmp $e\n";
	$d = $acc if $d eq "acc";
	$e = $acc if $e eq "acc";
	return $d > $e if ($cmp eq ">");
	return $d < $e if ($cmp eq "<");
}

sub e_expr {
	my ($b, $op, $c, $acc) = @_;
	# print "Evaluating: acc = $b $op $c\n";
	$b = $acc if $b eq "acc";
	$c = $acc if $c eq "acc";
	my $mul = $op eq "-" ? -1 : 1;
	return $b + $mul * $c;
}

sub e_stmt {
	my ($b, $op, $c, $d, $cmp, $e, $acc) = @_;
	if (e_cond($d, $cmp, $e, $acc)) {
		$acc = e_expr($b, $op, $c, $acc);
	}
	return $acc;
}

sub e_prog {
	my ($stmts, $from_idx, $acc) = @_;
	for (my $i = $from_idx; $i <= $#$stmts; $i++) {
		$acc = e_stmt(@{$stmts->[$i]}, $acc);
	}
	return $acc;
}

# Parses a statement into an array
sub p_stmt {
	my ($s) = @_;
	my $term = "[a-z]+";
	my $num = "[+-]?[0-9]+";
	my ($a, $b, $op, $c, $d, $cmp, $e) = ($s =~ m/($term) = ($term|$num) ([+-]) ($term|$num)(?:$| if ($term) ([<>]) ($num))/);
	return [$b, $op, $c, $d, $cmp, $e];
}

sub inv_cond {
	# TODO
}

sub inv_expr {
	my ($b, $op, $c, @accs) = @_;
	# Inverse of acc1 = acc0 - $c is acc0 = acc1 + $c. Inverse of acc1 = $c - acc0 is acc0 = $c - acc1
	# print "Inverting acc = $b $op $c\n";
	my @accs0;
	if ($b eq "acc") {
		@accs0 = map { $_ + ($op eq "-" ? -1 : 1) * -$c } @accs;
	} elsif ($c eq "acc") {
		@accs0 = map { $b + ($op eq "-" ? -1 : 1) * $_ } @accs;
	} else {
		die "Can't handle this yet\n";
	}
	# print join(",", @accs0), "\n";
	return @accs0;
}

sub inv_stmt {
	my ($b, $op, $c, $d, $cmp, $e, @accs) = @_;
	my @accs0 = inv_expr($b, $op, $c, @accs); # The result "before" this operation
	my @pass = ();
	for my $a (@accs0) {
		if (e_cond($d, $cmp, $e, $a)) {
			# If the previous value passed the cond, then it's possible
			push @pass, $a;
		}
	}
	@accs = (@pass, @accs);
	# print "After: accs = ", join(",", @accs), "\n";
	return @accs;
}

sub uniq {
	my %seen = ();
	grep { !$seen{$_}++} @_;
}

our %is_valid = ();

sub valid {
	my ($stmts, $from_idx, @cands) = @_;
	my @val = ();
	our %is_valid;
	for my $cand (@cands) {
		my $cand1 = $cand;
		my $i;
		my @visited = ();
		for ($i = $from_idx; $i < $#$stmts; $i++) {
			push @visited, [$i, $cand1];
			# print "Visiting $cand1 at index $i\n";
			my $cand1 = e_stmt(@{$stmts->[$i]}, $cand1); # compute the candidate after running this line
			if (exists $is_valid{$i+1,$cand1}) {
				print "We already know that $cand1 at $i is ", $is_valid{$i+1, $cand1}, "\n";
				# if we've already checked if it's valid from here on, save it and all visited
				for my $v (@visited) {
					my ($idx,$cand2) = @{$v};
					$is_valid{$idx,$cand2} = $is_valid{$i+1,$cand1};
				}
				last;
			}
		}
		if ($i == $#$stmts+1) {
			# no early exit, so we ran the entire program.
			# cand1 contains our final result, so if it's correct we store valid for
			# the entire path
			# print "result was: $cand1\n";
			for my $v (@visited) {
				my ($idx,$cand2) = @{$v};
				my $vvv = $cand1 == 2026;
				# print "that means $idx, $cand2 was ", $vvv, "\n";
				$is_valid{$idx,$cand2} = $vvv;
			}
		}

		print "Checking $from_idx, $cand which is ", $is_valid{$from_idx, $cand}, "\n";
		if ($is_valid{$from_idx,$cand}) {
			push @val, $cand;
		}
	}
	return @val;
}

# Evaluate the inverse of the program, takes a list of results and returns a
# list of initial accumulators that produce it
sub inv_prog {
	my ($stmts, @accs) = @_;
	for (my $i = $#$stmts; $i >= 0; $i--) {
		# print "$i, Inverting: ", join(" ", @{$stmts->[$i]}), "\n";
		@accs = inv_stmt(@{$stmts->[$i]}, @accs);
		# print "After inverting ", $#accs+1, "\n";
		@accs = uniq(sort {$a - $b} @accs);
		# print "After unique ", $#accs+1, "\n";
		@accs = valid $stmts, $i, @accs;
		print "For line: $i After valid ", $#accs+1, "\n";
	}
	return @accs;
}

my @stmts;
while (<>) {
	chomp;
	push @stmts, p_stmt $_;
}

my @cands = inv_prog(\@stmts, 2026);
map { print "$_\n" } @cands; 
