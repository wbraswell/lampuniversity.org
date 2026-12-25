#!/usr/bin/bash
# Copyright © 2026, William N. Braswell, Jr.. All Rights Reserved. This work is Free & Open Source; you can redistribute it and/or modify it under the same terms as Perl 5.
# check syntax of Perl source code files
VERSION='0.001'

# check the syntax of a single Perl source file
check_file() {
    # silently ignore arguments surrounded by square brackets
    [[ "$1" == \[*\] ]] && return

    # check Perl syntax and display all output, errors, and warnings
    perl -c -- "$1"
}

# match either a square-bracketed label or a whitespace-delimited file path,
# allowing spaces, tabs, and line breaks between individual arguments
token_pattern='^[[:space:]]*(\[[^]]*\]|[^[:space:]]+)($|[[:space:]])'

# process each command-line argument sequentially, in its original order
for arg in "$@"; do
    # determine whether the argument specifies an input file
    if [[ "$arg" == --input=* ]]; then
        # remove the input flag prefix and read the entire specified file;
        # if reading fails, continue to the next command-line argument
        input=$(<"${arg#--input=}") || continue

        # extract one bracketed label or file path at a time from the input
        while [[ "$input" =~ $token_pattern ]]; do
            # retrieve the extracted label or file path without surrounding whitespace
            file_path=${BASH_REMATCH[1]}

            # remove the matched text from the input before the next iteration
            input=${input:${#BASH_REMATCH[0]}}

            # process the extracted argument using the same function as ordinary arguments
            check_file "$file_path"
        done
    else
        # process an ordinary command-line argument directly
        check_file "$arg"
    fi
done
