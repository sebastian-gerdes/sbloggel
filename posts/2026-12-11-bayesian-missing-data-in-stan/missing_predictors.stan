data {
  int<lower=1> N;
  vector[N] y;

  int<lower=0, upper=N> N_mis1;
  int<lower=0, upper=N> N_mis2;
  array[N_mis1] int<lower=1, upper=N> idx_mis1;
  array[N_mis2] int<lower=1, upper=N> idx_mis2;
  vector[N] x1_filled;
  vector[N] x2_filled;

  // 0 selects normal(0, 1). 1 selects uniform(lower, upper).
  int<lower=0, upper=1> uniform_x1;
  int<lower=0, upper=1> uniform_x2;
  real lower_x1;
  real<lower=lower_x1> upper_x1;
  real lower_x2;
  real<lower=lower_x2> upper_x2;
}
transformed data {
  real lo1 = uniform_x1 ? lower_x1 : negative_infinity();
  real hi1 = uniform_x1 ? upper_x1 : positive_infinity();
  real lo2 = uniform_x2 ? lower_x2 : negative_infinity();
  real hi2 = uniform_x2 ? upper_x2 : positive_infinity();
}
parameters {
  real beta0;
  real beta1;
  real beta2;
  real<lower=0> sigma;
  vector<lower=lo1, upper=hi1>[N_mis1] x1_mis;
  vector<lower=lo2, upper=hi2>[N_mis2] x2_mis;
}
model {
  vector[N] x1 = x1_filled;
  vector[N] x2 = x2_filled;

  x1[idx_mis1] = x1_mis;
  x2[idx_mis2] = x2_mis;

  // A uniform density is constant between the parameter bounds.
  if (!uniform_x1) x1_mis ~ std_normal();
  if (!uniform_x2) x2_mis ~ std_normal();

  beta0 ~ normal(0, 2);
  beta1 ~ normal(0, 2);
  beta2 ~ normal(0, 2);
  sigma ~ normal(0, 1);

  y ~ normal(beta0 + beta1 * x1 + beta2 * x2, sigma);
}
