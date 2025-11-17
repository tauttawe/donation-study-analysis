function posterior = getPosterior(prior,newdata,thresholds,var)
    stepSize = 1;
    steps = min(thresholds) : stepSize : max(thresholds);
    for s = 1:max(steps)
        joints(1,s) = getJoint(prior(s), newdata, s, var)*stepSize;
    end
    posterior = getJoint(prior(thresholds),newdata,thresholds,var) - ...
        logsumexp(joints);
end