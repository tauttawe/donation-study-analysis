function joint = getJoint(prior,newdata,thresholds,var)
      joint = prior + log(normpdf(thresholds,newdata,var));
end