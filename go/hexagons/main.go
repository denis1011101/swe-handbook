package main

import (
    "bufio"
    "fmt"
    "os"
    "strings"
)

func main() {
    in := bufio.NewReader(os.Stdin)
    out := bufio.NewWriter(os.Stdout)
    defer out.Flush()

    var numHexagons int
    fmt.Fscan(in, &numHexagons)
    for hexIdx := 0; hexIdx < numHexagons; hexIdx++ {
        var width, height int
        fmt.Fscan(in, &width, &height)

        fmt.Fprint(out, strings.Repeat(" ", height))
		fmt.Fprintln(out, strings.Repeat("_", width))

        for upperRow := 0; upperRow < height; upperRow++ {
            fmt.Fprint(out, strings.Repeat(" ", height-1-upperRow))
            fmt.Fprint(out, "/")
            fmt.Fprint(out, strings.Repeat(" ", width+2*upperRow))
            fmt.Fprintln(out, "\\")
        }

        for lowerRow := height - 1; lowerRow >= 0; lowerRow-- {
            fmt.Fprint(out, strings.Repeat(" ", height-1-lowerRow))
            fmt.Fprint(out, "\\")
            if lowerRow == 0 {
                fmt.Fprint(out, strings.Repeat("_", width+2*lowerRow))
            } else {
                fmt.Fprint(out, strings.Repeat(" ", width+2*lowerRow))
            }
            fmt.Fprintln(out, "/")
        }
    }
}