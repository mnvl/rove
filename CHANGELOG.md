# Changelog

All notable changes to rove are written here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [3.2.0] - 2026-12-31

### Added

- pyrove: `OctreeTriangle3.insert_triangles(triangles, payloads)` adds the triangles of an `(N, 3, 3)` float32 array, each with its
  payload of an `(N,)` int32 array, as an `insert()` of each does and in one call, with other Python threads running. Arrays of
  different lengths and a corner that is NaN or infinite are `ValueError` (it names the triangle), with nothing added; arrays of
  another type, shape or order are `TypeError`.
- `critically_damped(value, velocity, target, target_velocity, omega, dt)`: the critically damped spring after a target moving at a
  steady velocity, its exact solution (it runs with the target, `2 target_velocity / omega` behind it; any cut of the time ends in
  the same place). `omega` must be over 0. In Python too, for numbers and vectors.

### Changed

- `frustum::test_intersection` of a box asks each plane of the one corner farthest along its normal, not of all eight: the same answer (to the rounding, for a box that touches a plane), several
  times cheaper.
- The Python bindings' sources are in `src/` (`python_bindings.cc`, `bind_*.cc`), as edge's are, and no longer in `python/`. An
  install has the same headers as before: the bindings' are left out.

## [3.1.0] - 2026-12-06

### Added

- `operator <`, `<=`, `>` and `>=` of two vectors of the same type: lexicographic (the first component that differs decides, as
  `std::array`'s), equal where `==` is. `std::set`, `std::map`, `std::sort` and `std::ranges::sort` take it by default, and a
  vector is `std::totally_ordered`. Only the components' `<` is used, so `dfloat` vectors have it too.

### Changed

- Code written for rove 2, where `<` of two vectors was every component's, compiles again and means another thing: "below" is
  `all_less`. `std::min`, `std::max` and `std::clamp` of vectors now compile too, and pick one whole vector by this order;
  `rove::min`, `max` and `clamp` are still component by component.

### Removed

- rove's `std::less` of a vector: the standard's, through `operator <`, is the same order. A `std::set` or `std::map` of vectors
  did not compile with libc++ (Xcode 26's), which passes over a `std::less` of the key type for its `operator <`.

## [3.0.1] - 2026-11-07

What the independent review of 3.0.0 found.

### Fixed

- `aabb::trace`: a ray that starts or ends in the box, a touch at `t_max`, a flat box; it works in 2D too, where it was not implemented.
- `obb::test_collision`: every separating axis, for the whole of the time interval, and time forward from `t_min`.
- `obb::test_intersection`: all 15 axes.
- `heightfield`: columns and rows the right way round, `y_under` between rows, positions left of the field, and `trace` from inside its box,
  answering in world space with the time of the ray it was given.
- `cone::bounds` holds the whole cone.
- `sphere` against rays and segments, `plane::query_intersection(plane, ray&)`, the excentres of `triangle`, the contact point of
  `triangle::collide`, `triangle::query_intersection(triangle, segment&)` (it did not compile), `triangle::contains` far from the origin.
- `aabb::extend` by an empty box. `aabb<2>::edges_count`.
- `pcg32::uniform` and `weighted` of whole numbers.
- `first_contact` could never return when the tolerance was below float resolution.
- `m.inverse(m)` and `m.transpose(m)`. `axes_to_world` reports its failure. Matrices with no usable inverse and projections of no size throw.
- `vec<N>` for N of 5 or more is a whole type. `vec::to_axis_angle` is the rotation vector's axis and angle.
- Parallel lines are told by the angle between them, not the length of their directions.
- `segment::contains` includes its ends. `ray::distance` of a ray of no direction. `abs(0.0f)` is +0. `normalize` and `normalize_or_zero` agree
  at the extremes.
- `contact_info` is fully defined on a miss. `a_star` ends a search of an unbounded scorer: `limit_cells`, 2^26 by default.
- An octree build ends for any input, and is an error for items in a box that is empty or not finite.
- dfloat: every template takes it, as the README said, and it builds with warnings as errors.
- An installed rove links with any compiler: LTO is now opt-in. Its headers are SYSTEM to consumers, and rove's parent directory is off their
  include path; `<rove/src/x.h>` works in any checkout, from FetchContent and from an install. The headers compile after `<windows.h>`.
- pyrove: crashes on an index past a matrix, a malformed pickle, a tree used from another thread. `pip install -e` imports. Every value type
  compares, hashes, pickles and copies by value. `raycast_batch` at any distance, and read-only arrays. `first_contact` of two spheres, and the
  free functions the README names. `repr` shows every digit and the true type. Stubs made by the wheel's build, `py.typed`, and `help(pyrove)` lists every
  function and overload.

### Added

- `rove::isfinite`, `rove::isnan` and `rove::floor`, for code templated on the scalar, as `rove::sin`.
- `<rove/version.h>`: `ROVE_VERSION`. `a_star::limit_cells`. `octree::copy_unbuilt`. `pcg32::state`, `increment`, `from_state`.

### Changed

- `matrix::rotation(vec)` and `matrix::rotate(vec)` are gone: they took Euler angles, and `rotation`'s documentation said a rotation vector. Use
  `rotation(alpha, beta, gamma)` and `rotate(alpha, beta, gamma)`, or a quaternion: `rotation(from_rotation_vector(v))` for a rotation vector.
- `Mat.inverse()` of a singular matrix raises `SingularMatrixError`, both a `ValueError` and the `RuntimeError` it was.

## [3.0.0] - 2026-11-06

First public release.
