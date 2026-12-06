import dateFormatter from "./dateFormatter";

describe("Frontend date formatting", () => {
  test.each([
    ["2020-01-01T12:00:00", "January 1, 2020"],
    ["2024-02-29T12:00:00", "February 29, 2024"],
    ["2026-12-31T12:00:00", "December 31, 2026"],
    ["2026-07-04T12:00:00", "July 4, 2026"],
    ["2026-11-09T12:00:00", "November 9, 2026"],
  ])("formats %s correctly", (input, expected) => {
    expect(dateFormatter(input)).toBe(expected);
  });

  test("accepts a Date object", () => {
    const date = new Date(2026, 5, 15, 12);

    expect(dateFormatter(date)).toBe("June 15, 2026");
  });
});
