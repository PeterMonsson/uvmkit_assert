How to use
==========

How to run unit tests
---------------------

    SVUNIT_INSTALL=$PWD/../svunit PATH=$PATH:$PWD/../svunit/bin runSVUnit -c -Wno-WIDTH -o obj_dir -c_arg "-I../src" -c_arg "-I../tests/stub"


Aternaltive way to run unit tests
---------------------------------

This doesn't appear to work currently.

    cd ..
    . .code_agent/bin/activate
    cd uvmkit_check
    SVUNIT_INSTALL=`pwd`/../svunit/ PATH=$PATH:$SVUNIT_INSTALL/bin buildSVUnit
    python ../code_agent/verilator-cli.py -f .svunit.f --top-module testrunner

