package aoc2026

import "core:os"
import "core:fmt"
import "core:flags"
import "common"
import "day01"
import "day02"
import "day03"
import "day04"
import "day05"
import "day06"
import "day07"
import "day08"
import "day09"
import "day10"
import "day11"
import "day12"

Options :: struct {
    day: string `args:"pos=0,required" usage:"Day to solve."`,
    data: string `args:"pos=1" usage:"Data file name. (default: example)"`,
}

main :: proc() {
    opt: Options
    flags.parse_or_exit(&opt, os.args)
    if opt.data == "" {
        opt.data = "example"
    }

    data := load_data_or_exit(opt.day, opt.data)
    defer common.destroy_data(&data)

    r, ok := get_runners()[opt.day]
    if !ok {
        fmt.printfln("day not supported: %s", opt.day)
        os.exit(2)
    }

    r(data) // invoke the runner
}

load_data_or_exit :: proc(day, mode: string) -> common.Data {
    path := fmt.tprintf("./%s/input/%s.dat", day, mode)
    data, data_err := common.load_data(path)
    if data_err != .None {
        fmt.printfln("error loading data from %s: %s", path, data_err)
        os.exit(1)
    }
    return data
}

get_runners :: proc() -> map[string]proc(common.Data) {
    runners: map[string]proc(common.Data)
    runners["day01"] = day01.run
    runners["day02"] = day02.run
    runners["day03"] = day03.run
    runners["day04"] = day04.run
    runners["day05"] = day05.run
    runners["day06"] = day06.run
    runners["day07"] = day07.run
    runners["day08"] = day08.run
    runners["day09"] = day09.run
    runners["day10"] = day10.run
    runners["day11"] = day11.run
    runners["day12"] = day12.run
    return runners
}
