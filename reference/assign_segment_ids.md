# Assign segment labels whenever data gap exceeds a given threshold.

Used to assign gaps so geom_line will not draw a straight line between
observations at the beginning and end of a large data gap.

## Usage

``` r
assign_segment_ids(dat, gap_length_mins = 90)
```

## Arguments

- dat:

  Data frame with columns variable, sensor_depth_at_low_tide_m, and
  timestamp\_.

- gap_length_mins:

  Numeric value. For gaps greater than this value (in minutes), a line
  will not connect the observations at the start and end of the gap.

## Value

Returns dat with two extra columns: time_diff_mins and segment_id
