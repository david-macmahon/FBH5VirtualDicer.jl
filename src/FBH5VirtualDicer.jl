module FBH5VirtualDicer

using HDF5, Blio

export virtual_dice

"""
    virtual_dice(fbh5in, fbh5out_name, chans)

Virtually dice `chans` from `fbh5in` to `fbh5out_name`.

If `fbh5in` is a file name, that file will be opened, used, and closed.  If
`fbh5in` is an `HDF5.File` object, it will be used but not closed.  This latter
usage is good for creating multiple diced files from a single input file, but be
sure to close `fbh5in` before using the diced files to avoid "file close degree
doesn't match" errors.

`fbh5out_name` is always a filename.  Existing output files will not be
overwritten unless `force=true` is passed.
"""
function virtual_dice(fbh5in::HDF5.File, fbh5out_name::AbstractString, chans::AbstractRange; force=false)
    # Check for overwrite potential
    !force && ispath(fbh5out_name) && error("output file exists and force=false")

    # Validate chans
    isempty(chans) && error("channel range cannot be empty")
    step(chans) < 1 && error("cannot reverse channels")
    first(chans) < 1 && error("first channel must be >= 1")
    fbh = Filterbank.Header(fbh5in)
    last(chans) > fbh[:nchans] && error("last channel must be <= $(fbh[:nchans])")
    
    # Open output file (virtually diced)
    fbh5out = h5open(fbh5out_name, "w")

    # Copy file level attributes
    fileattrs = attributes(fbh5in)
    for k in keys(fileattrs)
        write_attribute(fbh5out, k, fileattrs[k][])
    end

    # Get size of "data" dataset
    szin = size(fbh5in["data"])

    # Virtual dataspace for output file(s)
    vspace = dataspace(length(chans), szin[2], szin[3])
    # Source file and dataset names
    srcfile = HDF5.filename(fbh5in)
    srcdset = "data"
    # Source file hyperslab dataspace
    srcspace = HDF5.hyperslab(fbh5in["data"], chans, 1:szin[2], 1:szin[3])

    # Virtual mapping object
    vmap = HDF5.VirtualMapping(vspace, srcfile, srcdset, srcspace)

    # Create virtual dataset "data" in output file
    newds = create_dataset(fbh5out, "data", datatype(fbh5in["data"]), vspace; virtual=[vmap])

    if haskey(fbh5in["data"], "DIMENSION_LABELS")
        write_attribute(fbh5out["data"],
            "DIMENSION_LABELS", fbh5in["data"]["DIMENSION_LABELS"][]
        )
    end

    # Modify Filterbank header to match channel subset
    fch1out = Filterbank.chanfreq(fbh, first(chans))
    fbh[:fch1] = fch1out
    fbh[:nchans] = length(chans)

    # Write the Filterbank header to attributes of the new dataset
    write(newds, fbh)

    close(newds)
    close(vspace)
    close(srcspace)
    close(fbh5out)
end

function virtual_dice(fbh5in_name, fbh5out_name, chans; force=false)
    h5open(fbh5->virtual_dice(fbh5, fbh5out_name, chans; force), fbh5in_name)
end

end # module FBH5VirtualDicer