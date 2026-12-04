package day04

barcode_match :: proc(pattern, barcode: string) -> bool {
    if len(pattern) != len(barcode) {
        return false
    }
    for i in 0..<len(barcode) {
        p := pattern[i]
        c := barcode[i]
        if p != c && p != '?' {
            return false
        }
    }
    return true
}

barcode_generate :: proc(segment: string, length: int) -> string {
    res := make([]u8, length)
    seg_len := len(segment)
    for i in 0..<length {
        res[i] = segment[i % seg_len]
    }
    return string(res)  // ownership moved
}