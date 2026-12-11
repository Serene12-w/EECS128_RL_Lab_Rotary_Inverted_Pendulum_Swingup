function angles = lab6b_test_angles(seed)
%LAB6B_TEST_ANGLES Match the Lab 6A reset ranges with held-out seeds.
stream = RandStream('mt19937ar','Seed',seed);
offsets = (2*rand(stream,1,2)-1)*pi/4;
angles = offsets + [0,pi];
end
