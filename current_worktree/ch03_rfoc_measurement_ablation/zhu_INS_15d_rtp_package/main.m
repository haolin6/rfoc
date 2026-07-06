function Results = main()
% MAIN Run the 15D INS/SAR filter screening package.

setup_package_paths();
PackageCfg = default_15d_package_config();
CandidateRegistry = get_candidate_filter_registry_15d();
Results = run_filter_screening_15d(PackageCfg, CandidateRegistry);
end
