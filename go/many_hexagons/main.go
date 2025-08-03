package main

import (
	"bufio"
	"fmt"
	"os"
)

func main() {
	var m, n, width, height, k int
	in := bufio.NewReader(os.Stdin)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()

	fmt.Fscan(in, &m, &n, &width, &height, &k)

	rows := n + 2
	cols := m + 2

	screen := make([][]rune, rows)
	for i := range screen {
		screen[i] = make([]rune, cols)
		for j := range screen[i] {
			screen[i][j] = ' '
		}
	}

	screen[0][0], screen[0][cols-1] = '+', '+'
	screen[rows-1][0], screen[rows-1][cols-1] = '+', '+'
	for j := 1; j < cols-1; j++ {
		screen[0][j], screen[rows-1][j] = '-', '-'
	}
	for i := 1; i < rows-1; i++ {
		screen[i][0], screen[i][cols-1] = '|', '|'
	}

	patternWidth := width + 2

	for r := 0; r < n; r++ {
		y := r + 1

		if r == 0 {
			for c := 0; c < m; c += patternWidth {
				x := 1 + c
				for i := 0; i < width; i++ {
					if x+1+i < cols-1 {
						screen[y][x+1+i] = '_'
					}
				}
			}
		} else if r%2 == 1 {
			for c := 0; c < m; c += patternWidth {
				x := 1 + c
				if x-1 > 0 {
					screen[y][x-1] = '_'
				}
				if x < cols-1 {
					screen[y][x] = '/'
				}
				if x+width+1 < cols-1 {
					screen[y][x+width+1] = '\\'
				}
			}
		} else {
			for c := 0; c < m; c += patternWidth {
				x := 1 + c
				if x < cols-1 {
					screen[y][x] = '\\'
				}
				for i := 0; i < width; i++ {
					if x+1+i < cols-1 {
						screen[y][x+1+i] = '_'
					}
				}
				if x+width+1 < cols-1 {
					screen[y][x+width+1] = '/'
				}
			}
		}
	}
	for i := 0; i < rows; i++ {
		for j := 0; j < m+2; j++ {
			fmt.Fprint(out, string(screen[i][j]))
		}
		fmt.Fprintln(out)
	}
}