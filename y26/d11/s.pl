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
	my ($stmts, $acc) = @_;
	for my $s (@{$stmts}) {
		$acc = e_stmt(@{$s}, $acc);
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

# Evaluate the inverse of the program, takes a list of results and returns a
# list of initial accumulators that produce it
sub inv_prog {
	my ($stmts, @accs) = @_;
	for my $s (reverse @{$stmts}) {
		@accs = inv_stmt(@{$s}, @accs);
		@accs = uniq sort @accs;
		print "Now we have ", $#accs+1, "\n";
	}
	return @accs;
}

my @stmts;
while (<>) {
	chomp;
	push @stmts, p_stmt $_;
}

my @cands = inv_prog(\@stmts, 2026);
for my $cand (@cands) {
	my $res = e_prog(\@stmts, $cand);
	if ($res == 2026) {
		print $cand, "\n";
	}
}

