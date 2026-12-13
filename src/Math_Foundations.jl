module Math_Foundations

using Reexport
@reexport using Symbolics, Nemo, Plots, LaTeXStrings, Dates, AMRVW, Polynomials, GeometryBasics

# Backend selection must run at load time, not at precompile time, hence __init__.
# Non-interactive processes (CI, docs builds) count as headless too.
function __init__()
    if haskey(ENV, "CI") || get(ENV, "GKSwstype", "") == "100" || !isinteractive()
        ENV["GKSwstype"] = "100"  # Force GKS headless mode
        gr(show=false)            # Disable plot display
    else
        gr()
    end
end

# Exports...
export nth_root
# Pure computational functions (no plotting dependencies)
export calculate_parabola_roots_amrvw, calculate_parabola_roots_polynomial, calculate_parabola_roots_quadratic
# Integrated plotting functions (computation + visualization)
export plot_parabola_roots_amrvw, plot_parabola_roots_polynomial, plot_parabola_roots_quadratic
export plot_hyperbola, plot_hyperbola_axes_varx, plot_hyperbola_axes_direct
export expa2x
export accrued, accrued_apr
export triangle_area_perim


# Re-export the @variables macro
eval(:(export @variables))

include("basic_maths.jl")

end # module