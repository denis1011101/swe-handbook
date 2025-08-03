package main

import (
    "bufio"
    "fmt"
    "math"
    "os"
    "strings"
)

var in *bufio.Reader
var out *bufio.Writer

type State [4]int
type Point struct{ R, C float64 }
type Cell struct{ R, C int }
type Triangle struct{ R, C, TIdx int }

var (
    STATE_TO_CHAR = map[State]string{
        {0, 0, 0, 0}: ".", {1, 1, 1, 1}: "#",
        {1, 0, 0, 0}: "^", {0, 1, 0, 0}: ">", {0, 0, 1, 0}: "v", {0, 0, 0, 1}: "<",
        {1, 1, 0, 0}: "/", {0, 0, 1, 1}: "/",
        {1, 0, 0, 1}: "\\", {0, 1, 1, 0}: "\\",
        {1, 0, 1, 0}: "x", {0, 1, 0, 1}: "x",
        {1, 0, 1, 1}: "\\", {0, 1, 1, 1}: "/",
        {1, 1, 1, 0}: "/", {1, 1, 0, 1}: "\\",
    }
)

func getCoord(p, n, m int) Point {
    if p >= 1 && p <= m+1 {
        return Point{R: 0, C: float64(p - 1)}
    }
    p -= (m + 1)
    if p >= 1 && p <= n {
        return Point{R: float64(p), C: float64(m)}
    }
    p -= n
    if p >= 1 && p <= m {
        return Point{R: float64(n), C: float64(m - p)}
    }
    p -= m
    return Point{R: float64(n - p), C: 0}
}

func getTriangleCenter(r, c, tIdx int) Point {
    switch tIdx {
    case 0:
        return Point{R: float64(r) + 0.25, C: float64(c) + 0.5}
    case 1:
        return Point{R: float64(r) + 0.5, C: float64(c) + 0.75}
    case 2:
        return Point{R: float64(r) + 0.75, C: float64(c) + 0.5}
    default:
        return Point{R: float64(r) + 0.5, C: float64(c) + 0.25}
    }
}

func getTriangleFromCoords(r, c float64) (int, int, int) {
    nr, nc := int(math.Floor(r)), int(math.Floor(c))
    fr, fc := r-float64(nr), c-float64(nc)
    if fr < fc {
        if fr < 1-fc {
            return nr, nc, 0
        }
        return nr, nc, 1
    }
    if fr > 1-fc {
        return nr, nc, 2
    }
    return nr, nc, 3
}

func solve() {
    var n, m, k int
    fmt.Fscan(in, &n, &m, &k)
    in.ReadString('\n')

    var triangles []Triangle
    for r := 0; r < n; r++ {
        line, _ := in.ReadString('\n')
        line = strings.TrimSpace(line)
        for c, char := range line {
            if char == '#' {
                for tIdx := 0; tIdx < 4; tIdx++ {
                    triangles = append(triangles, Triangle{r, c, tIdx})
                }
            }
        }
    }

    for i := 0; i < k; i++ {
        var p1Idx, p2Idx int
        fmt.Fscan(in, &p1Idx, &p2Idx)
        p1 := getCoord(p1Idx, n, m)
        p2 := getCoord(p2Idx, n, m)

        aLine := p1.R - p2.R
        bLine := p2.C - p1.C
        cLine := p1.C*p2.R - p2.C*p1.R
        denom := aLine*aLine + bLine*bLine

        if denom < 1e-9 {
            continue
        }

        for j, tri := range triangles {
            tCenter := getTriangleCenter(tri.R, tri.C, tri.TIdx)
            crossProduct := (tCenter.C-p1.C)*(p2.R-p1.R) - (tCenter.R-p1.R)*(p2.C-p1.C)
            if crossProduct < -1e-9 {
                commonTerm := -2 * (aLine*tCenter.C + bLine*tCenter.R + cLine) / denom
                reflC := tCenter.C + commonTerm*aLine
                reflR := tCenter.R + commonTerm*bLine
                nr, nc, nt := getTriangleFromCoords(reflR, reflC)
                triangles[j] = Triangle{nr, nc, nt}
            }
        }

        paper := make(map[Cell]State)
        if len(triangles) == 0 {
            fmt.Fprintln(out)
            continue
        }

        var keys []Cell
        for _, tri := range triangles {
            cell := Cell{tri.R, tri.C}
            state := paper[cell]
            state[tri.TIdx] = 1
            paper[cell] = state
        }
        for k := range paper {
            keys = append(keys, k)
        }

        minR, maxR := keys[0].R, keys[0].R
        minC, maxC := keys[0].C, keys[0].C
        for _, k := range keys {
            if k.R < minR {
                minR = k.R
            }
            if k.R > maxR {
                maxR = k.R
            }
            if k.C < minC {
                minC = k.C
            }
            if k.C > maxC {
                maxC = k.C
            }
        }

        var outputGrid []string
        for rOut := minR; rOut <= maxR; rOut++ {
            var rowStr strings.Builder
            for cOut := minC; cOut <= maxC; cOut++ {
                char, found := STATE_TO_CHAR[paper[Cell{rOut, cOut}]]
                if !found {
                    rowStr.WriteString(".")
                } else {
                    rowStr.WriteString(char)
                }
            }
            outputGrid = append(outputGrid, rowStr.String())
        }

        startRow, endRow := 0, len(outputGrid)-1
        for startRow <= endRow && strings.Count(outputGrid[startRow], ".") == len(outputGrid[startRow]) {
            startRow++
        }
        for endRow >= startRow && strings.Count(outputGrid[endRow], ".") == len(outputGrid[endRow]) {
            endRow--
        }

        finalMinC, finalMaxC := -1, -1
        if startRow <= endRow {
            for r := startRow; r <= endRow; r++ {
                for c, char := range outputGrid[r] {
                    if char != '.' {
                        if finalMinC == -1 || c < finalMinC {
                            finalMinC = c
                        }
                        if c > finalMaxC {
                            finalMaxC = c
                        }
                    }
                }
            }
        }

        if finalMinC == -1 {
            fmt.Fprintln(out)
        } else {
            for r := startRow; r <= endRow; r++ {
                fmt.Fprintln(out, outputGrid[r][finalMinC:finalMaxC+1])
            }
            fmt.Fprintln(out)
        }
    }
}

func main() {
    in = bufio.NewReader(os.Stdin)
    out = bufio.NewWriter(os.Stdout)
    defer out.Flush()

    var t int
    fmt.Fscan(in, &t)
    for i := 0; i < t; i++ {
        solve()
    }
}