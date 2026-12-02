all: solve

solve: solve.s
	clang -nostdlib -e _start -lSystem -arch arm64 $^ -o $@
