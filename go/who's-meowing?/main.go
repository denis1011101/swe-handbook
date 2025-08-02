package main

import (
    "bufio"
    "fmt"
    "math"
    "os"
    "sort"
    "strconv"
    "strings"
)

func main() {
    scanner := bufio.NewScanner(os.Stdin)
    const maxCapacity = 1024 * 1024
    buf := make([]byte, maxCapacity)
    scanner.Buffer(buf, maxCapacity)

    out := bufio.NewWriter(os.Stdout)
    defer out.Flush()

    scanner.Scan()
    t, _ := strconv.Atoi(scanner.Text())

    var winners []string

    for t > 0 {
        t--
        scanner.Scan()
        n, _ := strconv.Atoi(scanner.Text())

        scores := make(map[string]int)
        var action string

        if n == 0 {
            continue
        }

        winners = winners[:0]

        for n > 0 {
            n--
            scanner.Scan()
            line := scanner.Text()

            colonPos := strings.IndexByte(line, ':')
            speaker := line[:colonPos]
            statement := line[colonPos+2:]

            var target string
            var points int

            if strings.HasPrefix(statement, "I am") {
                target = speaker
                if strings.Contains(statement, " not ") {
                    points = -1
                } else {
                    points = 2
                }
            } else {
                firstSpacePos := strings.IndexByte(statement, ' ')
                target = statement[:firstSpacePos]
                if strings.Contains(statement, " not ") {
                    points = -1
                } else {
                    points = 1
                }
            }

            if action == "" {
                lastSpacePos := strings.LastIndexByte(statement, ' ')
                action = statement[lastSpacePos+1 : len(statement)-1]
            }

            scores[target] += points
            if _, ok := scores[speaker]; !ok {
                scores[speaker] = 0
            }
        }

        maxScore := math.MinInt
        for _, score := range scores {
            if score > maxScore {
                maxScore = score
            }
        }

        for name, score := range scores {
            if score == maxScore {
                winners = append(winners, name)
            }
        }
        sort.Strings(winners)

        for _, winner := range winners {
            fmt.Fprintf(out, "%s is %s.\n", winner, action)
        }
    }
}