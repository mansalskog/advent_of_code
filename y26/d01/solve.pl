#!/usr/bin/env perl
open(F,$ARGV[0]);
$n{$_}++while(<F>);
@n=sort{$n{$b}<=>$n{$a}}keys%n;
print$n[0]*$n[1]*$n[2]," ",@n[-3]*$n[-2]*$n[-1];
