import { render, screen } from '@testing-library/react'
import { describe, expect, it } from 'vitest'
import App from './App'

describe('PeopleFlow setup', () => {
  it('does not claim database connectivity before Supabase is configured', () => {
    render(<App />)
    expect(screen.getByText('Connect your Supabase project')).toBeTruthy()
  })
})
