functions {
  #include likelihood.stan
}
data {
  int<lower=0> N;
  vector<lower=0>[N] month;
  vector[N] y; // log10 measurement or sample-specific log10 limit
  array[N] int<lower=0, upper=1> censored;
  vector[3] prior_center; // log(beta), log(alpha/beta - 1), logit(b)
  vector<lower=0>[3] prior_sd;
  real<lower=0> sigma_scale;
}
parameters {
  vector[3] theta;
  real<lower=0> sigma;
}
transformed parameters {
  real beta = exp(theta[1]);
  real alpha = beta * (1 + exp(theta[2]));
  real b = inv_logit(theta[3]);
}
model {
  theta ~ normal(prior_center, prior_sd);
  sigma ~ normal(0, sigma_scale);
  for (i in 1:N) {
    target += observation_loglik(y[i], censored[i], month[i], alpha, beta, b, sigma);
  }
}
