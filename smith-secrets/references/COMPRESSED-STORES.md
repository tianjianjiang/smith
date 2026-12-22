# Scanning a compressed store

Full detail supporting `../SKILL.md`. This is an example, not a rule: one
case of "a count of 0 is evidence only for what the command could read".

## Why raw bytes are not enough

- A store that compresses its blocks can hold a value that a scan of its
  raw bytes does not match
- The count of such a scan says only that the raw bytes hold none

## Example: LevelDB table files with Snappy blocks

- A table file is data blocks, meta blocks, a metaindex block, an index
  block and a fixed-size footer; each data block is formatted, then
  "optionally compressed" ([table_format.md](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/doc/table_format.md#line=3,15), [table_format.md](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/doc/table_format.md#line=25,30))
- The footer holds the block handles (offset and size) of the metaindex and
  index blocks and ends with a magic number ([table_format.md](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/doc/table_format.md#line=45,53))
- Each stored block is followed by a 5-byte trailer: a 1-byte compression
  type and a 32-bit checksum ([format.h](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/table/format.h#line=77,79), [table_builder.cc](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/table/table_builder.cc#line=198,204))
- Type 0 is no compression, 1 is Snappy and 2 is Zstandard; the default is
  Snappy ([options.h](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/include/leveldb/options.h#line=24,31), [options.h](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/include/leveldb/options.h#line=131,132))
- A block is stored uncompressed when compression saves less than 12.5%, so
  one file mixes both forms ([table_builder.cc](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/table/table_builder.cc#line=160,168))
- A Snappy stream starts with the uncompressed length as a varint, then
  holds literals and copies ([format_description.txt](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/format_description.txt#line=17,26), [format_description.txt](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/format_description.txt#line=30,44))
- A literal is stored as it was, and a copy points back into data decoded
  earlier ([format_description.txt](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/format_description.txt#line=46,60), [format_description.txt](https://github.com/google/snappy/blob/946606459314e55d029c85f9a8c46f8809467f0f/format_description.txt#line=62,72))
- So a value lies whole in the raw bytes only where it falls inside one
  literal or inside an uncompressed block; a value that the compressor
  replaced with a copy, wholly or in part, is not there
- The write-ahead log, the `.log` file, has no compression, and a raw scan
  covers it; tables are the `.ldb` files, `.sst` in older databases
  ([log_format.md](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/doc/log_format.md#line=74,75), [filename.cc](https://github.com/google/leveldb/blob/29465588d3dfdc80fba5e198037582b8fdb5dd60/db/filename.cc#line=27,40))

## Steps for such a file

- Read the footer, then the index block, to get the block handles
- Read each block with its trailer, and decode it by the type byte: type 0
  as it is, type 1 with a Snappy decoder that follows the format
  description, type 2 with a Zstandard decoder
- Count matches in the decoded entries with the counting forms of
  `../SKILL.md`; print the counts per file and nothing of the entries
- Report the raw count and the decoded count side by side: a decoded count
  above the raw count shows what a raw scan misses

## Other stores

- A store of another format needs its own format description: find where
  its blocks begin, decode them, then count
