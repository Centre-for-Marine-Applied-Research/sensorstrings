#' Returns colour palette based on the unique values of
#' sensor_depth_at_low_tide_m
#'
#' @details Returns a discrete colour scale palette from the viridis package
#'   (Option D). If there are 6 or less unique values of
#'   \code{sensor_depth_at_low_tide_m}, the palette will have 6 colours. If
#'   there are more than 6 unique values of \code{sensor_depth_at_low_tide_m},
#'   there will be one colour for each depth.
#'
#' @param dat Data frame with at least one column. The column name must include
#'   the string "low_tide".
#'
#' @return Returns a vector of hex colours from the viridis palette (Option D,
#'   direction = -1).
#'
#' @importFrom viridis viridis
#' @importFrom dplyr contains select
#'
#' @export
#'
#' @examples
#' # 3 depths: a 6-colour palette
#' ss_get_colour_palette(data.frame(sensor_depth_at_low_tide_m = c(2, 5, 15)))
#'
#' # 8 depths: one colour per depth
#' ss_get_colour_palette(data.frame(sensor_depth_at_low_tide_m = 1:8))

ss_get_colour_palette <- function(dat) {
  n_depth <- dat |>
    select(contains("low_tide"))

  if(ncol(n_depth) > 1) {
    stop("More than one column named with the string low_tide detected in dat.")
  }

  n_depth <- n_depth |>
    distinct() |>
    nrow()

  if (n_depth > 6) {
    colour_palette <- viridis(n_depth, option = "D", direction = -1)
  } else {
    colour_palette <- viridis(6, option = "D", direction = -1)
  }

  colour_palette
}

#' Returns nice major and minor breaks and label format based on timespan of the
#' data
#'
#' @param dat Data frame with at least one column: \code{timestamp_utc}
#'   (POSIXct).
#'
#' @importFrom dplyr between
#'
#' @return Returns a dataframe with 1 observation of 3 variables
#'   \code{date_breaks_major}, \code{date_breaks_minor},
#'   \code{date_labels_format}.
#' @noRd

get_xaxis_breaks <- function(dat){

  # timespan of the data
  dat <- rename(dat, timestamp_ = contains("timestamp"))
  timespan <- difftime(max(dat$timestamp_), min(dat$timestamp_), units = "days")
  timespan <- round(unclass(timespan)[1])

  if(timespan <= 2){
    date_breaks_major = "12 hour"
    date_breaks_minor = "12 hour"
    date_labels_format = "%Y-%m-%d %H:%M"
  }

  if(between(timespan, 3, 5)){
    date_breaks_major = "1 day"
    date_breaks_minor = "1 day"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 6, 10)){
    date_breaks_major = "2 day"
    date_breaks_minor = "1 day"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 11, 40)){
    date_breaks_major = "1 week"
    date_breaks_minor = "1 week"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 41, 60)){
    date_breaks_major = "2 week"
    date_breaks_minor = "2 week"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 61, 240)){
    date_breaks_major = "1 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 241, 480)){
    date_breaks_major = "2 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 481, 660)){
    date_breaks_major = "3 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 661, 840)){
    date_breaks_major = "4 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 841, 960)){
    date_breaks_major = "5 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 961, 1460)){
    date_breaks_major = "6 month"
    date_breaks_minor = "1 month"
    date_labels_format = "%Y-%m-%d"
  }

  if(between(timespan, 1461, 3100)){
    date_breaks_major = "12 months"
    date_breaks_minor = "2 months"
    date_labels_format = "%Y-%m-%d"
  }

  if(timespan > 3100){
    date_breaks_major = "18 months"
    date_breaks_minor = "3 months"
    date_labels_format = "%Y-%m-%d"
  }

  data.frame(
    date_breaks_major = date_breaks_major,
    date_breaks_minor = date_breaks_minor,
    date_labels_format = date_labels_format
  )
}

#' Create plot labels from variable names
#'
#' @param dat Data frame of Water Quality data with variables in long format.
#'
#' @param new_line Logical argument indicating whether to place the units of the
#'   y-axis on a new line. If \code{FALSE}, the default, the variable name and
#'   units are on the same line.
#'
#' @return Returns \code{dat} with an additional column \code{variable_label}.
#'
#' @importFrom dplyr left_join mutate
#'
#' @noRd

create_variable_labels <- function(dat, new_line = FALSE) {

 dat <- dat |>
   left_join(ss_vars, by = "variable") |>
   select(-c(report_entry, ylims_min, ylims_max))

 if(isTRUE(new_line)) {
   dat <- dat |>
     mutate(
       variable_label = ordered(label_new_line, levels = ss_vars$label_new_line)
     )
 } else{
   dat <- dat |>
     mutate(
       variable_label = ordered(label_no_new_line, levels = ss_vars$label_no_new_line)
     )
 }

 dat |>
   select(-c(label_new_line, label_no_new_line))
}

#' Check the y-limit arguments of ss_plot_variables()
#'
#' @param standard_ylims Value of \code{standard_ylims}.
#' @param ylims Value of \code{ylims}.
#'
#' @return Returns \code{NULL} invisibly, or stops with an error.
#'
#' @noRd

check_ylims <- function(standard_ylims, ylims) {

  if (!isTRUE(standard_ylims) && !isFALSE(standard_ylims)) {
    stop("`standard_ylims` must be TRUE or FALSE.")
  }

  if (is.null(ylims)) return(invisible(NULL))

  if (!is.list(ylims) || is.null(names(ylims)) || any(names(ylims) == "")) {
    stop(
      "`ylims` must be a named list, e.g., ",
      "list(ph_ph = c(7, 9), salinity_psu = c(20, 35))."
    )
  }

  bad_names <- setdiff(names(ylims), ss_vars$variable)
  if (length(bad_names) > 0) {
    stop(
      "Names in `ylims` must be variable names. Not recognized: ",
      paste(bad_names, collapse = ", "), ".\nValid names: ",
      paste(ss_vars$variable, collapse = ", ")
    )
  }

  ok <- vapply(
    ylims,
    function(x) is.null(x) ||
      (length(x) == 2 && (is.numeric(x) || all(is.na(x)))),
    logical(1)
  )
  if (!all(ok)) {
    stop(
      "Each element of `ylims` must be NULL or a numeric vector of length 2. ",
      "Check: ", paste(names(ylims)[!ok], collapse = ", ")
    )
  }

  invisible(NULL)
}

#' Assign segment labels whenever data gap exceeds a given threshold.
#'
#' Used to assign gaps so geom_line will not draw a straight line between
#' observations at the beginning and end of a large data gap.
#'
#' @param dat Data frame with columns variable, sensor_depth_at_low_tide_m, and
#'   timestamp_.
#'
#' @param gap_length_mins Numeric value. For gaps greater than this value (in
#'   minutes), a line will not connect the observations at the start and end of
#'   the gap.
#'
#' @importFrom dplyr arrange coalesce group_by mutate ungroup
#'
#' @returns Returns dat with two extra columns: time_diff_mins and segment_id

assign_segment_ids <- function(dat, gap_length_mins = 90) {
  dat |>
    arrange(variable, sensor_depth_at_low_tide_m, timestamp_) |>
    group_by(variable, sensor_depth_at_low_tide_m) |>
    mutate(
      time_diff_mins = as.numeric(
        difftime(timestamp_, dplyr::lag(timestamp_), units = "mins")
      ),
      segment_id = cumsum(
        coalesce(time_diff_mins > gap_length_mins, FALSE)
      )
    ) |>
    ungroup()
}
