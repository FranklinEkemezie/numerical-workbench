
clc, clearvars, close all;

addpath('../../src');

f = @(x) x ^ 3 - x - 2;

options.tolerance = 0.0001;
options.max_iterations = 10;

[root, info] = bisection(f, 1, 4, options);

printf("root: %d\n", root);