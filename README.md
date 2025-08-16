# `FBH5VirtualDicer.jl`

Virtually dice your large FBH5 files by channel ranges

## Overview

`FBH5VirtualDicer.jl` is for use with Filterbank HDF5 files (i.e. HDF5 files
that contain SIGPROC Filterbank data).  `FBH5VirtualDicer.jl` provides a single
function, `virtual_dice`, that will create an output FBH5 file with a virtual
`"data"` dataset that refers to a subset of channels in the input FBH5 file.

* `fbh5in`: An FBH5 filename or an open `HDF5.File` object for an FBH5 file.
* `fbh5out_name`: A string specifying the output FBH5 file name.
* `chans`: A `Range` (e.g. `1:2^20`) specifying the subset of channels to use.

The attributes of the input FBH5 file will copied over to attributes of the
output FBH5 file, but with `fch1` and `nchans` modified to reflect the selected
subset of channels.

By default, `virtual_dice` will not overwrite existing output files, but you can
force overwriting by passing keyword argument `force=true`.

## Example

```julia
using HDF5, FBH5VirtualDicer

# Input file name
fbh5in_name = "/path/to/manymanychannels_fbh5_file.h5"

# Get parts of input file name for building output file names
stem, ext = splitext(basename(fbh5in_name))

# Open input file
fbh5in = h5open(fbh5in_name)

# Dice the first 2^20 channels
virtual_dice(fbh5in, "$(stem)_cc0$ext", 1:2^20; force=true)

# Dice the second 2^20 channels
virtual_dice(fbh5in, "$(stem)_cc1$ext", (1:2^20) .+ 2^20; force=true)

# Close the input file
close(fbh5in)
```

## Installation

1. This package and one of its dependencies are available in a separate registry.
The easiest way to install them is to add this as a new registry to your Julia
configuration:

   ```julia
   julia> import Pkg
   julia> Pkg.Registry.add(url="https://github.com/david-macmahon/MyJuliaRegistry")
   ```

   This can also be done in `pkg>` mode (press `]` at the start of a line in the
   REPL to enter `pkg>` mode):

   ```julia
   pkg> registry add https://github.com/david-macmahon/MyJuliaRegistry
   ```

2. Add `FBH5VirtualDicer` to your environment:

   ```julia
   julia> Pkg.add("FBH5VirtualDicer")
   ```

   Or, in `pkg>` mode:

   ```julia
   pkg> add FBH5VirtualDicer
   ```
