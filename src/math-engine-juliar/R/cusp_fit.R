if (!require("cusp")) {
	install.package("cusp", repos = "https://cloud.r-project.org")
	library(cusp)
}

fit_cusp_parameters <- function(x_vec) {
	if (length(x_vec) < 20) {
		return(c(alpha = 0.0, beta = 0.0))
	}

	tryCatch({
		dat <- data.frame(y = x_vec)
		fit <- cusp(y ~ 1, alpha ~ 1, beta ~ 1, data = dat)

		cf <- coef(fit)
		alpha_est <- as.numeric(cf["alpha.(intercept)"])
		beta_est <- as.numeric(cf["beta.(Intercept)"])

		return(c(alpha = alpha_est, beta = beta_est))
	}, error = function(e) {
		return(c(alpha = 0.0, beta = 0.0))
	})
}

