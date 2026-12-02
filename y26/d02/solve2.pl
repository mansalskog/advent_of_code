#!/usr/bin/perl -ln

sub t{(index"roygbv"x2,$_,$_[0]%6+1)-$_[0]%6} # find next index of $_ in color list, starting from $_[0] and looping around 

$s+=t$s,$n{$_}++for/./g; # sum deltas for each input char and store number of repetitions
print$s;

for(/./g){ # once for each char in input line
	$b=0;
	for(keys%n){
		$n{$_}&&($d=t$r)>$b&&($b=$d,$a=$_) # if $_ has repetitions left and delta is larger than best delta, save it
	}
	$r+=$b;--$n{$a}; # add to sum and decerement repetitions
}
print$r;
