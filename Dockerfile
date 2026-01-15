FROM ubuntu:24.04

# Install SWI-Prolog and testing library
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        swi-prolog \
        swi-prolog-test && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy Prolog source files
COPY solver.pl test_solver.pl ./

# Default command: run an interactive Prolog session with the solver loaded
CMD ["swipl", "solver.pl"]
