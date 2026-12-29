#include <mpi.h>
#include <stdio.h>
#include <math.h>

int main(int argc, char **argv) {
    int rank, size;
    const long long n = 100000000LL;

    double local_sum = 0.0;
    double global_sum = 0.0;
    double step = 1.0 / n;

    MPI_Init(&argc, &argv);

    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    MPI_Barrier(MPI_COMM_WORLD);
    double start = MPI_Wtime();

    for (long long i = rank; i < n; i += size) {
        double x = (i + 0.5) * step;
        local_sum += 4.0 / (1.0 + x * x);
    }

    MPI_Reduce(
        &local_sum,
        &global_sum,
        1,
        MPI_DOUBLE,
        MPI_SUM,
        0,
        MPI_COMM_WORLD
    );

    double elapsed = MPI_Wtime() - start;
    double max_elapsed = 0.0;

    MPI_Reduce(
        &elapsed,
        &max_elapsed,
        1,
        MPI_DOUBLE,
        MPI_MAX,
        0,
        MPI_COMM_WORLD
    );

    if (rank == 0) {
        double pi = global_sum * step;

        printf("Processes: %d\n", size);
        printf("Iterations: %lld\n", n);
        printf("Estimated PI: %.12f\n", pi);
        printf("Absolute error: %.12e\n",
               fabs(pi - acos(-1.0)));
        printf("Execution time: %.6f seconds\n",
               max_elapsed);
    }

    MPI_Finalize();

    return 0;
}
