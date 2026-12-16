package main

import "fmt"

func Example_dvipngArgs() {
	fmt.Println(dvipngArgs(800, "Transparent", "", "out.png"))
	// Output: [-D 800 -T tight -bg Transparent -o out.png formula.dvi]
}
