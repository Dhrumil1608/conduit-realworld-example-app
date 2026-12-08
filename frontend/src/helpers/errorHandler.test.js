import errorHandler from "./errorHandler";

describe("Frontend API error handling", () => {
  beforeEach(() => {
    vi.spyOn(console, "log").mockImplementation(() => {});
    vi.spyOn(console, "dir").mockImplementation(() => {});
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  test.each([
    [401, "Authentication required"],
    [403, "Access forbidden"],
    [404, "Resource not found"],
    [422, "Validation failed"],
    [500, "Internal server error"],
  ])("handles HTTP %i correctly", (status, message) => {
    const error = {
      response: {
        status,
        data: {
          errors: {
            body: [message],
          },
        },
      },
    };

    let thrown = false;

    try {
      errorHandler(error);
    } catch (actualError) {
      thrown = true;
      expect(actualError).toBe(message);
    }

    expect(thrown).toBe(true);
    expect(console.log).toHaveBeenCalledWith(
      error.response,
      message,
    );
  });

  test("handles network errors without an HTTP response", () => {
    const error = new Error("Network error");

    expect(() => errorHandler(error)).not.toThrow();
    expect(console.log).toHaveBeenCalledWith(error);
  });

  test("handles unsupported HTTP status codes", () => {
    const error = {
      response: {
        status: 503,
        data: {},
      },
    };

    expect(() => errorHandler(error)).not.toThrow();
    expect(console.dir).toHaveBeenCalledWith(error);
  });
});
