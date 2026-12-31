# uClibc-ng Git Version Testing Fork

This fork is used to test the current Git version of uClibc-ng on many
combinations of architecture, compiler, kernel and configuration.

**Test results: <https://uclibc-ng.tangotanzen.de/ci/>**

The tests run on our own CI, <https://github.com/lordrasmus/uclibc-ng-ci>. It
holds the targets and their uClibc-ng configurations, and tests every push to
master of this repository and of
[uclibc-ng-test](https://github.com/lordrasmus/uclibc-ng-test).

To reproduce a result, [uc_devel](https://github.com/lordrasmus/uclibc-ng-dev)
downloads the kernel, toolchain and configuration of a target. The toolchains
have been built for Ubuntu 22.04 but may also work on other distributions.

Discord: <https://discord.gg/x7xm7EXW>

Upstream: <https://uclibc-ng.org/>
