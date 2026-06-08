import { isValidElement } from "react";
import { describe, expect, it } from "vitest";

import RootLayout, { metadata } from "./layout";

describe("RootLayout", () => {
  it("sets the product metadata", () => {
    expect(metadata.title).toBe("ClosureOS");
    expect(metadata.description).toBe("Post-employment compliance and delivery workflow");
  });

  it("wraps route content in the document shell", () => {
    const content = <main>Case workspace</main>;
    const element = RootLayout({ children: content });

    expect(isValidElement(element)).toBe(true);
    expect(element.type).toBe("html");
    expect(element.props.lang).toBe("en");
    expect(element.props.children.type).toBe("body");
    expect(element.props.children.props.children).toBe(content);
  });
});
