using Symbolics
using Nemo
using Plots
using LaTeXStrings
using AMRVW
using Polynomials

"""
    nth_root(x,n) → c
Calculate nth root of x handling negative x properly
"""
function nth_root(x, n)
    if x < 0
        if n % 2 == 1
            -abs(x)^(1/n)
        else
            Complex(x)^(1/n)
        end
    else
        x^(1/n)
    end
end

"""
    calculate_parabola_roots_amrvw(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> Vector{ComplexF64}
Pure computational function to find parabola roots using AMRVW.jl
Returns the roots without any plotting
"""
function calculate_parabola_roots_amrvw(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    return AMRVW.roots([a₀, a₁, a₂])
end

"""
    plot_parabola_roots_amrvw(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> (; roots, plot)
Find the roots of the parabola `a₂x² + a₁x + a₀` with AMRVW.jl and plot it.
`roots` holds the real roots in ascending order (empty if there are none); `plot` is the plot,
with the real roots marked on it
"""
function plot_parabola_roots_amrvw(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    all_roots = calculate_parabola_roots_amrvw(a₂, a₁, a₀)
    @variables x
    p = a₂ * x^2 + a₁ * x + a₀
    return plot_parabola(p, all_roots, a₂, a₁, a₀)
end

"""
    calculate_parabola_roots_polynomial(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> Vector{ComplexF64}
Pure computational function to find parabola roots using Polynomials.jl
Returns the roots without any plotting
"""
function calculate_parabola_roots_polynomial(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    p = Polynomials.Polynomial([a₀, a₁, a₂])  # Create polynomial instance
    return Polynomials.roots(p)
end

"""
    plot_parabola_roots_polynomial(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> (; roots, plot)
Find the roots of the parabola `a₂x² + a₁x + a₀` with Polynomials.jl and plot it.
`roots` holds the real roots in ascending order (empty if there are none); `plot` is the plot,
with the real roots marked on it
"""
function plot_parabola_roots_polynomial(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    all_roots = calculate_parabola_roots_polynomial(a₂, a₁, a₀)
    p = Polynomials.Polynomial([a₀, a₁, a₂])
    return plot_parabola(p, all_roots, a₂, a₁, a₀)
end

"""
    calculate_parabola_roots_quadratic(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> Vector{ComplexF64}
Pure computational function to find parabola roots using the quadratic formula
Returns the roots without any plotting
"""
function calculate_parabola_roots_quadratic(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    # Calculate roots using the quadratic formula
    discriminant = a₁^2 - 4 * a₂ * a₀
    root1 = (-a₁ + sqrt(Complex(discriminant))) / (2 * a₂)
    root2 = (-a₁ - sqrt(Complex(discriminant))) / (2 * a₂)
    return [root1, root2]
end

"""
    plot_parabola_roots_quadratic(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0) -> (; roots, plot)
Find the roots of the parabola `a₂x² + a₁x + a₀` with the quadratic formula and plot it.
`roots` holds the real roots in ascending order (empty if there are none); `plot` is the plot,
with the real roots marked on it
"""
function plot_parabola_roots_quadratic(a₂::Float64, a₁::Float64=0.0, a₀::Float64=0.0)
    all_roots = calculate_parabola_roots_quadratic(a₂, a₁, a₀)
    @variables x
    p = a₂ * x^2 + a₁ * x + a₀
    return plot_parabola(p, all_roots, a₂, a₁, a₀)
end

"""
    plot_parabola(p, r3::Union{Vector{Float64},Vector{ComplexF64}}, a₂::Float64, a₁::Float64, a₀::Float64) -> (; roots, plot)
Plot the parabola `p` with its real roots marked. `r3` holds all its roots, real and complex;
the returned `roots` are the real ones in ascending order
"""
function plot_parabola(p, r3::Union{Vector{Float64},Vector{ComplexF64}}, a₂::Float64, a₁::Float64, a₀::Float64)
    # Filter to get only real roots for plotting
    # need to broadcast the Union to ComplexF64 because otherwise imag function will think it has wrong type
    rc = ComplexF64.(r3)
    real_roots = sort([real(r) for r in rc if abs(imag(r)) < 1e-10])

    # Plot the parabola
    plt = plot(p, legend=false, xlims=[-4, 4], ylims=[-4, 4], framestyle=:origin)
    title!(plt, L"Plot\ of\ %$a₂ * x^2 + %$a₁ * x + %$a₀\\")

    if !isempty(real_roots)
        # Plot the roots at y=0 (where the parabola crosses the x-axis)
        scatter!(plt, real_roots, zeros(length(real_roots)), markersize=6, color=:red)
        # Add text annotations for the root values
        annotate!(plt, [(r, -0.2, text(round(r, digits=4), 8, :top)) for r in real_roots])
    end

    return (; roots = real_roots, plot = plt)
end

"""
    plot_hyperbola(a::Float64=1.0, h::Float64=0.0, k::Float64=0.0)
Plot hyperbola with equation y = a/(x-h) + k, where a,h and k are scaling parameters
"""
function plot_hyperbola(a::Float64=1.0, h::Float64=0.0, k::Float64=0.0)
    # Define ranges for x, avoiding x - h = 0 where function is undefined
    x_left = range(-10, h - 0.01, length=100)
    x_right = range(h + 0.01, 10, length=100)

    # Calculate y values using y = a/x + b
    y_left = [(a / (x - h))  + k for x in x_left]
    y_right = [(a / (x - h )) + k for x in x_right]

    # Create the plot
    plt = plot(
        xlims=(-10, 10),
        ylims=(-10, 10),
        aspect_ratio=:equal,
        framestyle=:origin,
        legend=false
    )

    # Plot each branch
    plot!(plt, x_left, y_left, color=:blue, linewidth=2)
    plot!(plt, x_right, y_right, color=:blue, linewidth=2)

    title!(plt, L"Plot\ of\ hyperbola\ y = \frac{%$a}{x-%$h} + %$k")

    return plt
end

"""
    plot_hyperbola_axes_varx(a::Float64, b::Float64)
Plot the hyperbola (x²/a²) - (y²/b²) = 1 from its symbolic equation solved for y
a and b are the semi-major and semi-minor axes; the branches open left and right from (±a, 0)
"""
function plot_hyperbola_axes_varx(a::Float64, b::Float64)
    @variables x
    # Upper half of both branches; only defined for |x| ≥ a
    f = b * sqrt((x^2)/(a^2) - 1)

    # Widen the window when the vertices would fall near or outside its edge
    lim = max(10, 2a)
    plt = plot(
        xlims=(-lim, lim),
        ylims=(-lim, lim),
        aspect_ratio=:equal,
        framestyle=:origin,
        legend=false
    )

    # Plot the upper and lower half of each branch, starting at the vertex
    for half in (f, -f), (from, to) in ((-lim, -a), (a, lim))
        plot!(plt, half, from, to, color=:blue, linewidth=2)
    end

    title!(plt, L"Plot\ of\ hyperbola\ \frac{x^2}{%$a^2} - \frac{y^2}{%$b^2} = 1")
    return plt
end

"""
    plot_hyperbola_axes_direct(a::Float64, b::Float64)
Plot the hyperbola (x²/a²) - (y²/b²) = 1 from points calculated with its equation solved for x
a and b are the semi-major and semi-minor axes; the branches open left and right from (±a, 0)
"""
function plot_hyperbola_axes_direct(a::Float64, b::Float64)
    # Widen the window when the vertices would fall near or outside its edge
    lim = max(10, 2a)

    # Solved for x, the equation is defined for every y, so each branch is one unbroken curve
    y_vals = range(-lim, lim, length=501)
    x_right = [a * sqrt(1 + (y^2) / (b^2)) for y in y_vals]
    x_left = -x_right

    # Create the plot
    plt = plot(
        xlims=(-lim, lim),
        ylims=(-lim, lim),
        aspect_ratio=:equal,
        framestyle=:origin,
        legend=false
    )

    # Plot both branches
    plot!(plt, x_left, y_vals, color=:blue, linewidth=2)
    plot!(plt, x_right, y_vals, color=:blue, linewidth=2)

    title!(plt, L"Plot\ of\ hyperbola\ \frac{x^2}{%$a^2} - \frac{y^2}{%$b^2} = 1")
    return plt
end

"""
    expa2x(a::Real,x::Real)
exponential function where a > 0 and x is any Real
"""
expa2x(a::Real,x::Real) = a>0 ? a^x : println("a must be a positive real")
"""
    accrued_apr(i::Real,p::Real,c::Int64) -> Float64
i is interest, p is period (1 = one year), c is capital
return accrued value using daily apr for interest
"""
function accrued_apr(i::Real,p::Real,c::Int64)
    # calculate daily apr interest rate for a year
    apr = expa2x(1+(i/100)/365,365)
    c * expa2x(apr,p)
end
"""
    accrued(i::Real,p::Real,c::Int64) -> Float64
i is interest, p is period (1 = one year), c is capital
return accrued value
"""
function accrued(i::Real,p::Real,c::Int64)
    c * expa2x(1+(i/100),p)
end

"""
    triangle_area_perim(a::Float64, b::Float64, c::Float64) -> Float64
Calculate ρ, area and perimeter of a triangle using Heron's formula
"""
function triangle_area_perim(a::Float64, b::Float64, c::Float64)
    s = (a + b + c) / 2
    ρ = sqrt(((s - a) * (s - b) * (s - c))/s)
    area = ρ * s
    #   area = sqrt(s * (s - a) * (s - b) * (s - c))    
    #   area = 0.25 * sqrt((a + b + c) * (b + c - a) * (a + c- b) * (a + b- c))
    perimeter = a + b + c
    return ρ, area, perimeter
end
