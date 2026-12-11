functions {
  #include likelihood.stan
}
data {
  int<lower=1> J;
  int<lower=0> N;
  array[N] int<lower=1, upper=J> id;
  vector<lower=0>[N] month;
  vector[N] y;
  array[N] int<lower=0, upper=1> censored;
  vector[3] prior_center;
  vector<lower=0>[3] prior_sd;
  real<lower=0> sigma_scale;
}
parameters {
  vector[3] center;
  vector<lower=0>[3] spread;
  matrix[3, J] z;
  vector<lower=0>[J] sigma;
}
transformed parameters {
  vector[J] alpha;
  vector[J] beta;
  vector[J] b;
  for (j in 1:J) {
    vector[3] theta = center + spread .* z[, j];
    beta[j] = exp(theta[1]);
    alpha[j] = beta[j] * (1 + exp(theta[2]));
    b[j] = inv_logit(theta[3]);
  }
}
model {
  center ~ normal(prior_center, prior_sd);
  spread ~ normal(0, 0.6);
  to_vector(z) ~ std_normal();
  sigma ~ normal(0, sigma_scale);
  for (i in 1:N) {
    int j = id[i];
    target += observation_loglik(y[i], censored[i], month[i], alpha[j], beta[j], b[j], sigma[j]);
  }
}
