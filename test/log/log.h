#pragma once
#include <cstdio>
#define ALOGW(...) do { fprintf(stderr, "W: "); fprintf(stderr, __VA_ARGS__); fprintf(stderr, "\n"); } while(0)
