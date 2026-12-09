"use client";

import { ChangeEvent } from "react";

export type SelectOption = { value: string; label: string };

export function NumberField({
  label,
  unit,
  value,
  onChange,
  helpText,
}: {
  label: string;
  unit?: string;
  value: string;
  onChange: (v: string) => void;
  helpText?: string;
}) {
  return (
    <label className="block">
      <span className="sd-label">
        {label}
        {unit && <span className="ml-1 font-normal normal-case text-foreground-muted">({unit})</span>}
      </span>
      <input
        type="number"
        step="any"
        className="sd-input mt-1"
        placeholder="Unknown / not supplied"
        value={value}
        onChange={(e: ChangeEvent<HTMLInputElement>) => onChange(e.target.value)}
      />
      {helpText && <span className="mt-1 block text-xs text-foreground-muted">{helpText}</span>}
    </label>
  );
}

export function SelectField({
  label,
  options,
  value,
  onChange,
  helpText,
}: {
  label: string;
  options: SelectOption[];
  value: string;
  onChange: (v: string) => void;
  helpText?: string;
}) {
  return (
    <label className="block">
      <span className="sd-label">{label}</span>
      <select
        className="sd-input mt-1"
        value={value}
        onChange={(e: ChangeEvent<HTMLSelectElement>) => onChange(e.target.value)}
      >
        <option value="">Unknown / not supplied</option>
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
      {helpText && <span className="mt-1 block text-xs text-foreground-muted">{helpText}</span>}
    </label>
  );
}

export function TextField({
  label,
  value,
  onChange,
  placeholder,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  placeholder?: string;
}) {
  return (
    <label className="block">
      <span className="sd-label">{label}</span>
      <input
        type="text"
        className="sd-input mt-1"
        placeholder={placeholder ?? "Unknown / not supplied"}
        value={value}
        onChange={(e: ChangeEvent<HTMLInputElement>) => onChange(e.target.value)}
      />
    </label>
  );
}
