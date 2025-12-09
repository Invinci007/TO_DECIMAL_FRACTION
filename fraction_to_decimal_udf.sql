CREATE OR REPLACE FUNCTION fraction_to_decimal(S STRING)
RETURNS FLOAT
LANGUAGE JAVASCRIPT
AS $$
  if (S === null || typeof S !== 'string' || S.trim() === '') {
    return null;
  }

  S = S.trim();

  // First, handle all cases that do NOT involve a fraction separator '/'.
  // This correctly parses integers and floats, both positive and negative (e.g., '100', '-50', '1.5').
  if (S.indexOf('/') === -1) {
    // If it's a valid number, return it as a float.
    if (!isNaN(S)) {
      return parseFloat(S);
    }
    // Otherwise, it's an invalid string like "abc".
    else {
      return null;
    }
  }

  // --- From here, we handle strings that contain a '/' ---

  // Check for invalid characters. Allow digits, '/', space, and a leading '-'.
  if (/[^-0-9\s\/]/.test(S)) {
    return null;
  }

  // If a hyphen exists, it MUST be the very first character.
  if (S.lastIndexOf('-') > 0) {
    return null;
  }

  let isNegative = false;
  if (S.startsWith('-')) {
    isNegative = true;
    S = S.substring(1); // Work with the positive version of the string from now on.
  }

  // After stripping the potential '-', check for multiple spaces or slashes.
  if ((S.match(/\s/g) || []).length > 1 || (S.match(/\//g) || []).length > 1) {
      return null;
  }

  let whole = 0;
  let fraction = S;

  if (S.includes(' ')) {
    const parts = S.split(' ');
    // A mixed number must have exactly two parts, e.g., "1 1/8"
    if (parts.length !== 2 || !parts[1].includes('/')) return null;

    whole = parseFloat(parts[0]);
    fraction = parts[1];
  }

  const fracParts = fraction.split('/');
  if (fracParts.length !== 2) {
      return null;
  }

  const numerator = parseFloat(fracParts[0]);
  const denominator = parseFloat(fracParts[1]);

  // Ensure all parts are valid numbers and denominator is not zero.
  if (isNaN(whole) || isNaN(numerator) || isNaN(denominator) || denominator === 0) {
    return null;
  }

  // Denominator cannot be negative in a fraction.
  if (denominator < 0) {
      return null;
  }

  const result = whole + (numerator / denominator);

  return isNegative ? -result : result;
$$;

-- Examples:
-- SELECT fraction_to_decimal('3/4');
-- SELECT fraction_to_decimal('1 1/8');
-- SELECT fraction_to_decimal('1/4');
-- SELECT fraction_to_decimal('3/16');
-- SELECT fraction_to_decimal('1 5/8');
-- SELECT fraction_to_decimal('1/8');
-- SELECT fraction_to_decimal('1/2');
-- SELECT fraction_to_decimal('3/8');
-- SELECT fraction_to_decimal('1');
-- SELECT fraction_to_decimal('99');
-- SELECT fraction_to_decimal('100');
-- SELECT fraction_to_decimal('abc');

-- Negative Number Examples:
-- SELECT fraction_to_decimal('-1/2');
-- SELECT fraction_to_decimal('-1 1/8');
-- SELECT fraction_to_decimal('-10');
