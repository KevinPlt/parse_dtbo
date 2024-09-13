# parse_dtbo
This is a script allowing to parse Device Tree Blob for Overlay (DTBO) android partition in order to extract all Device Tree Blobs (DTB) and convert it in Device Tree String (DTS) files.

# Dependencies
- [libufdt-master-utils github repo](https://github.com/viciouspup=libufdt-master-utils)
- *dtc* linux command (device-tree-compiler package)

# Usage
```bash
$ ./extract_dts_from_dto.sh -h
Extract all Device Tree Blobs (dtb) to Device Tree Strings (dts) from a Device Tree Overlay (dto) image/partition

Usage: ./extract_dts_from_dto.sh [-v|-h] -d /path/to/dto_image

   -d, --dto                  Device Tree Overlay image
   -v, --verbose              Enable verbosity
   -h, --help                 show this help
```

The script will create a temporary *workdir/* directory for each step of the extracting process. The finals DTS will be in the *out/* directory in .dts format.

# Sources
- [Device Tree Blob for Overlay](https://source.android.com/docs/core/architecture/dto/partitions)

# Thanks
- [viciouspup](https://github.com/viciouspup) for the python script on [libufdt-master-utils repository](https://github.com/viciouspup=libufdt-master-utils) in order to get informations about the DTBO partition.