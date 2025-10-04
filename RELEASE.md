# Release Checklist (v0.1.0)

- [ ] Ensure version is correct in `lib/scot_x1/version.rb`
- [ ] Update CHANGELOG (High-level: Manifest, Storage(Local+S3), ONNX adapter, CLI, Rails generator)
- [ ] All specs green locally: `bundle exec rspec`
- [ ] CI green on main
- [ ] Optional smoke: `bin/scot_x1 init`, `register`, `validate`, `promote`, `show`
- [ ] Tag release: `git tag -a v0.1.0 -m "scot_x1 v0.1.0" && git push --tags`
- [ ] Build and push gem (if publishing):
  - `gem build scot_x1.gemspec`
  - `gem push scot_x1-0.1.0.gem`
- [ ] Create GitHub Release with notes

## Post-release
- [ ] Open issues for v0.2.0 security features (sign/verify, policy engine)
- [ ] Document adapter roadmap (TF, TFLite)
