#include <errno.h>
int lzma_decomp(const char *file) { (void)file; errno = ENOTSUP; return -1; }
