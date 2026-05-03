# LC-3 Zeller's Day-of-the-Week

LC-3 assembly implementation of Zeller's Congruence to compute the day of the week for a given date.

Built for CIS-11 Computer Architecture.

## Goal

Given:
- Month
- Day
- Year

Output:
- A number from 0–6
- The corresponding day of the week

## Inputs

- x31F0 = month
- x31F1 = day
- x31F2 = year

## Output

- x31F3 = day index

## Build Plan

1. Load and preserve original inputs
2. Convert month to Zeller format
3. Adjust year for January/February
4. Split year into century and last two digits
5. Apply Zeller's formula
6. Compute result mod 7
7. Display day string

## Notes

This repository documents the build process step by step.
