#!/usr/bin/perl -lF,

sub r{
  my($s)=@_;
  my$l=length($s);
  for(1..$l/2){
    0==$l%$_ and substr($s,0,$_)x($l/$_)eq$s and return $_;
  }
  return 0;
}

for (@F) {
  @a=split/-/;
  for($i=$a[0];$i<=$a[1];$i++){
    $l=(length($i)+1)/2;
    $r=r($i);
    $r and $s+=$i;
    $r==2 and $t+=$i
  }
}
print$s;
