#include <stdint.h>
#include <stddef.h>
typedef struct { double *data; intptr_t len; } gs_f64_slice;
int64_t my_add(int64_t a, int64_t b) { return a + b; }
double my_dot(gs_f64_slice a, gs_f64_slice b) {
    intptr_t n = a.len < b.len ? a.len : b.len;
    double s = 0;
    for (intptr_t i=0; i<n; i++) s += a.data[i] * b.data[i];
    return s;
}
