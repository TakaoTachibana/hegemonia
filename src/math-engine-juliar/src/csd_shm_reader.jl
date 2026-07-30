module CsdShmReader

using Mmap

export CsdMetrics, ShmReader, read_latest_metrics

struct CsdMetrics
	sequence::UInt64
	ar1::Float64
	variance::Float64
	timestamp_ns::UInt64
end

struct ShmReader
	mapped_array::Vector{CsdMetrics}

	function ShmReader(shm_path::String = "/dev/shm/hegemonia_csd.dat")
		while !isfile(shm_path)
			sleep(0.05)
		end
		io = open(shm_path, "r+")
		mapped_array = mmap(io, Vector{CsdMetrics}, 1)
		new(mapped_array)
	end
end

@inline function read_latest_metrics(reader::ShmReader)::CsdMetrics
	return reader.mapped_array[1]
end

end # module

