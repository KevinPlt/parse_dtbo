#! /bin/bash

#########################
# The command line help #
#########################
function display_help() {
    echo "Extract all Device Tree Blobs (dtb) to Device Tree Strings (dts) from a Device Tree Overlay (dto) image/partition"
    echo
    echo "Usage: $0 [-v|-h] -d /path/to/dto_image"
    echo
    echo "   -d, --dto                  Device Tree Overlay image"
    echo "   -v, --verbose              Enable verbosity"
    echo "   -h, --help                 show this help"
    echo
    exit 1
}

function get_dt_entry_count() {
    tmp=$(cat $WORKDIR/dto.txt |grep dt_entry_count)
    count=$(awk '{ sub(/.*      dt_entry_count = /, ""); sub(/\n.*/, ""); print }' <<< "$tmp")
    echo $count
}

function get_dt_entry_offset() {
    tmp=$(cat $WORKDIR/dto.txt |grep -A 8 "dt_table_entry\[$1\]" |grep "dt_offset")
    offset_parsed=$(awk '{ sub(/.*      dt_offset = /, ""); sub(/\n.*/, ""); print }' <<< "$tmp")
    echo $offset_parsed
}

function get_dt_entry_size() {
    tmp=$(cat $WORKDIR/dto.txt |grep -A 8 "dt_table_entry\[$1\]" |grep "dt_size")
    size_parsed=$(awk '{ sub(/.*      dt_size = /, ""); sub(/\n.*/, ""); print }' <<< "$tmp")
    echo $size_parsed
}

WORKDIR="workdir/"
BUILDDIR="out/"

if [ -d "$WORKDIR" ]; 
then
    rm -r $WORKDIR
fi
if [ -d "$BUILDDIR" ]; 
then
    rm -r $BUILDDIR
fi

tmp=$1
verbosity="false"

if test -z "$tmp"; then
    display_help
    exit 1
fi

################################
# Check if parameters options  #
# are given on the commandline #
################################
while [[ "$#" -gt 0 ]];
do
    case "$1" in
        -d | --dto)
            if [ $# -ne 0 ]; then
                image="$2"   # You may want to check validity of $2
            fi
            shift
            ;;
        -v | --verbose)
            verbosity="true"
            shift
            ;;
        -h | --help)
            display_help  # Call your function
            exit 0
            ;;

        --) # End of all options
            shift
            break
            ;;
        -*)
            echo "Error: Unknown option: $1" >&2
            ## or call function display_help
            exit 1 
            ;;
        *)  # No more options
            break
            ;;
    esac
done

###################### 
# main #
######################
if test -z "$image";
then
    echo "Require DTO image"
    exit 1
fi

mkdir $WORKDIR
mkdir $BUILDDIR

python3 ./libufdt-master-utils/src/mkdtboimg.py dump $image > $WORKDIR/dto.txt
dtb_nb=$(get_dt_entry_count)
if [[ $verbosity == "true" ]]; 
then
    echo "Number of DTBs found : $dtb_nb"
fi

for ((i = 0; i < $dtb_nb; i++)); do
    offset=$(get_dt_entry_offset $i)
    size=$(get_dt_entry_size $i)

    if [[ $verbosity == "true" ]]; 
    then
        echo "dt_table_entry[$i] : off $offset, size $size"
        dd_suf="status=progress"
    else
        dd_suf="status=none"
        dtc_quiet="-q"
    fi
    dd if=$image of=${WORKDIR}${i}.dtb bs=1 skip=${offset} count=${size} conv=fsync ${dd_suf}
    dtc ${dtc_quiet} -I dtb -O dts -o ${BUILDDIR}${i}.dts ${WORKDIR}${i}.dtb
done

echo
echo "DONE"