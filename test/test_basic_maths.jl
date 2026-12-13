using Test

# Configure plotting for headless CI environments BEFORE loading Math_Foundations
ENV["GKSwstype"] = "100"  # Set GKS to use headless mode

using Math_Foundations

@testset "basic_maths.jl Tests" begin
    
    @testset "nth_root function" begin
        # Test positive numbers
        @test nth_root(8, 3) ≈ 2.0
        @test nth_root(16, 4) ≈ 2.0
        @test nth_root(25, 2) ≈ 5.0
        @test nth_root(1, 5) ≈ 1.0
        
        # Test negative numbers with odd roots (should return negative real)
        @test nth_root(-8, 3) ≈ -2.0
        @test nth_root(-27, 3) ≈ -3.0
        @test nth_root(-1, 5) ≈ -1.0
        
        # Test negative numbers with even roots (should return complex)
        result = nth_root(-4, 2)
        @test isa(result, Complex)
        @test abs(result) ≈ 2.0
        
        result = nth_root(-16, 4)
        @test isa(result, Complex)
        @test abs(result) ≈ 2.0
        
        # Test zero
        @test nth_root(0, 3) ≈ 0.0
        @test nth_root(0, 2) ≈ 0.0
    end
    
    @testset "expa2x function" begin
        # Test basic exponential operations
        @test expa2x(2, 3) ≈ 8.0
        @test expa2x(10, 2) ≈ 100.0
        @test expa2x(5, 0) ≈ 1.0
        @test expa2x(3, 1) ≈ 3.0
        
        # Test fractional exponents
        @test expa2x(4, 0.5) ≈ 2.0
        @test expa2x(9, 0.5) ≈ 3.0
        
        # Test that negative base returns nothing (due to println)
        @test expa2x(-2, 3) === nothing
        
        # Test zero base (edge case)
        result = expa2x(0, 3)
        @test result === nothing || result ≈ 0.0  # Could be either depending on implementation
    end
    
    @testset "Financial functions" begin
        @testset "accrued function" begin
            # Test simple compound interest
            # 1000 at 5% for 1 year should be 1050
            @test accrued(5, 1, 1000) ≈ 1050.0
            
            # 1000 at 10% for 2 years should be 1210
            @test accrued(10, 2, 1000) ≈ 1210.0
            
            # Test with zero interest
            @test accrued(0, 5, 1000) ≈ 1000.0
            
            # Test with zero principal
            @test accrued(5, 1, 0) ≈ 0.0
            
            # Test with zero period
            @test accrued(5, 0, 1000) ≈ 1000.0
        end
        
        @testset "accrued_apr function" begin
            # Test APR calculation
            # Results should be slightly higher than simple accrued due to daily compounding
            simple_result = accrued(5, 1, 1000)
            apr_result = accrued_apr(5, 1, 1000)
            @test apr_result > simple_result
            
            # Test with different parameters
            @test accrued_apr(10, 2, 1000) > accrued(10, 2, 1000)
            
            # Test with zero interest
            @test accrued_apr(0, 1, 1000) ≈ 1000.0
            
            # Test with zero principal
            @test accrued_apr(5, 1, 0) ≈ 0.0
        end
    end
    
    @testset "triangle_area_perim function" begin
        # Test equilateral triangle (3, 3, 3)
        ρ, area, perimeter = triangle_area_perim(3.0, 3.0, 3.0)
        @test perimeter ≈ 9.0
        @test area ≈ 3.897 atol=0.01  # √3/4 * 9 ≈ 3.897
        
        # Test right triangle (3, 4, 5)
        ρ, area, perimeter = triangle_area_perim(3.0, 4.0, 5.0)
        @test perimeter ≈ 12.0
        @test area ≈ 6.0  # Should be 6 for 3-4-5 triangle
        
        # Test isosceles triangle (5, 5, 6)
        ρ, area, perimeter = triangle_area_perim(5.0, 5.0, 6.0)
        @test perimeter ≈ 16.0
        @test area ≈ 12.0  # Can be calculated using Heron's formula
        
        # Test that all return values are positive for valid triangles
        ρ, area, perimeter = triangle_area_perim(7.0, 8.0, 9.0)
        @test ρ > 0
        @test area > 0  
        @test perimeter > 0
        
        # Test triangle inequality - this should work for valid triangles
        # but we'll test edge cases
        ρ, area, perimeter = triangle_area_perim(1.0, 1.0, 1.99)
        @test !isnan(area)  # Should be valid
        @test !isnan(ρ)
        
        # Test unit triangle
        ρ, area, perimeter = triangle_area_perim(1.0, 1.0, 1.0)
        @test perimeter ≈ 3.0
        @test area > 0
    end
    
    # COMPUTATIONAL TESTS - These should NEVER use try-catch, ensuring math is always tested
    @testset "Pure Computational Functions (Mathematics Only)" begin
        @testset "calculate_parabola_roots_quadratic" begin
            # Test quadratic formula: x^2 - 4 = 0, roots at ±2
            roots = calculate_parabola_roots_quadratic(1.0, 0.0, -4.0)
            @test length(roots) == 2
            @test sort(real.(roots)) ≈ [-2.0, 2.0] atol=1e-10
            
            # Test parabola with no real roots: x^2 + 1 = 0
            roots = calculate_parabola_roots_quadratic(1.0, 0.0, 1.0)
            @test length(roots) == 2
            @test all(r -> abs(imag(r)) > 0, roots)  # Should be complex
            @test abs(abs(roots[1]) - 1.0) < 1e-10   # Should have magnitude 1
            
            # Test perfect square: (x-3)^2 = x^2 - 6x + 9 = 0
            roots = calculate_parabola_roots_quadratic(1.0, -6.0, 9.0)
            @test length(roots) == 2
            @test all(r -> abs(real(r) - 3.0) < 1e-10, roots)  # Double root at x=3
        end
        
        @testset "calculate_parabola_roots_polynomial" begin
            # Test using Polynomials.jl: x^2 - 4 = 0
            roots = calculate_parabola_roots_polynomial(1.0, 0.0, -4.0)
            @test length(roots) == 2
            @test sort(real.(roots)) ≈ [-2.0, 2.0] atol=1e-10
            
            # Test linear case: 2x + 4 = 0 (should give root at -2)
            roots = calculate_parabola_roots_polynomial(0.0, 2.0, 4.0)
            @test length(roots) == 1
            @test real(roots[1]) ≈ -2.0 atol=1e-10
        end
        
        @testset "calculate_parabola_roots_amrvw" begin
            # Test using AMRVW.jl: x^2 - 4 = 0
            roots = calculate_parabola_roots_amrvw(1.0, 0.0, -4.0)
            @test length(roots) == 2
            @test isa(roots, Vector)
            # Note: AMRVW may return results in different format, so we test basic properties
            @test all(r -> isa(r, Number), roots)
        end
    end
    
    # No try/catch around the plotting calls: the headless setup above makes them work
    # everywhere, so an error is a defect and has to fail the suite.
    @testset "Plotting functions" begin
        # Points of every curve in a plot, without the NaNs Plots uses as separators
        curve_points(plt) = [(x, y) for s in plt.series_list for (x, y) in zip(s[:x], s[:y])
                             if isfinite(x) && isfinite(y)]

        @testset "$f" for f in (plot_parabola_roots_quadratic, plot_parabola_roots_polynomial,
                                plot_parabola_roots_amrvw)
            # x^2 - 2x - 1: real roots 1 ± √2, in ascending order
            res = f(1.0, -2.0, -1.0)
            @test res.roots ≈ [1 - sqrt(2), 1 + sqrt(2)] atol=1e-10
            @test res.plot isa Plots.Plot
            # First series is the parabola, second marks the roots on the x-axis
            @test length(res.plot.series_list) == 2
            parabola, marks = res.plot.series_list
            @test all(isapprox(y, x^2 - 2x - 1; atol=1e-8)
                      for (x, y) in zip(parabola[:x], parabola[:y]))
            @test marks[:x] ≈ res.roots
            @test all(iszero, marks[:y])

            # x^2 + 1: no real roots, so nothing to mark
            res = f(1.0, 0.0, 1.0)
            @test isempty(res.roots)
            @test length(res.plot.series_list) == 1
        end

        @testset "plot_hyperbola" begin
            for (args, (a, h, k)) in (() => (1.0, 0.0, 0.0), (2.0, 1.0, -3.0) => (2.0, 1.0, -3.0))
                plt = plot_hyperbola(args...)
                @test plt isa Plots.Plot
                @test length(plt.series_list) == 2
                @test all(isapprox((x - h) * (y - k), a; atol=1e-8) for (x, y) in curve_points(plt))
            end
        end

        # (12.0, 5.0): vertices outside the default ±10 window
        @testset "$f($a, $b)" for f in (plot_hyperbola_axes_varx, plot_hyperbola_axes_direct),
                                  (a, b) in ((1.0, 1.0), (2.0, 3.0), (12.0, 5.0))
            plt = f(a, b)
            @test plt isa Plots.Plot
            points = curve_points(plt)
            # The curve drawn is the one the title names, x²/a² - y²/b² = 1 ...
            @test all(isapprox(x^2 / a^2 - y^2 / b^2, 1; atol=1e-8) for (x, y) in points)
            # ... both branches reach their vertex, and the vertices are in view
            @test any(p -> isapprox(p[1], a) && abs(p[2]) < 1e-8, points)
            @test any(p -> isapprox(p[1], -a) && abs(p[2]) < 1e-8, points)
            @test Plots.xlims(plt)[2] > a
        end

        @testset "plotting writes no files" begin
            mktempdir() do dir
                cd(dir) do
                    plot_parabola_roots_quadratic(1.0, -2.0, -1.0)
                    plot_hyperbola()
                    plot_hyperbola_axes_varx(1.0, 1.0)
                    plot_hyperbola_axes_direct(1.0, 1.0)
                end
                @test isempty(readdir(dir))
            end
        end
    end
end
