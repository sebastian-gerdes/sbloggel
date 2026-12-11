real observation_loglik(real y, int censored, real month, real alpha,
                    real beta, real b, real sigma) {
  real mu = log_mix(b, -beta * month, -alpha * month) / log(10.0);
  if (censored == 1) {
    return normal_lcdf(y | mu, sigma);
  }
  return normal_lpdf(y | mu, sigma);
}
