
const errorHandler = require("./errorHandler");

const {
  UnauthorizedError,
  ForbiddenError,
  NotFoundError,
  ValidationError,
  FieldRequiredError,
  AlreadyTakenError,
} = require("../helper/customErrors");

describe("Backend error handling middleware", () => {
  let req;
  let res;
  let next;

  beforeEach(() => {
    req = {};

    res = {
      status: vi.fn().mockReturnThis(),
      json: vi.fn().mockReturnThis(),
    };

    next = vi.fn();

    vi.spyOn(console, "log").mockImplementation(() => {});
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  test.each([
    [
      "unauthorized request",
      new UnauthorizedError(),
      401,
      "You need to login first!",
    ],
    [
      "forbidden operation",
      new ForbiddenError("article"),
      403,
      "You are not the author of this article",
    ],
    [
      "missing resource",
      new NotFoundError("Article", "with this slug"),
      404,
      "Article not found with this slug",
    ],
    [
      "validation error",
      new ValidationError("Invalid input"),
      422,
      "Invalid input",
    ],
    [
      "required field missing",
      new FieldRequiredError("email"),
      422,
      "email is required",
    ],
    [
      "duplicate resource",
      new AlreadyTakenError("Username", "choose another"),
      422,
      "Username already exists.. choose another",
    ],
    [
      "unexpected internal error",
      new Error("Unexpected error"),
      500,
      "Unexpected error",
    ],
  ])(
    "returns the correct response for %s",
    (_description, error, statusCode, message) => {
      errorHandler(error, req, res, next);

      expect(res.status).toHaveBeenCalledTimes(1);
      expect(res.status).toHaveBeenCalledWith(statusCode);

      expect(res.json).toHaveBeenCalledTimes(1);
      expect(res.json).toHaveBeenCalledWith({
        errors: {
          body: [message],
        },
      });

      expect(next).not.toHaveBeenCalled();
    },
  );
});
