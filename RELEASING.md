# Publishing an image

The image's version is the version of the ComicsCache server inside it. Once the main repository has a version tag, push the
same tag here:

```sh
git switch main && git pull
git tag v0.2.0
git push origin v0.2.0
```

The **Image** workflow builds that version for amd64 and arm64, starts it to check it answers, and publishes
`ghcr.io/jm8515/comicscache` as `0.2.0` and `latest`. This is public straight away, so publish the main release first.

## Once

The `comicscache` package was first published by the main repository. Open it on your GitHub profile (**Packages**), then
**Package settings › Manage Actions access › Add repository**, choose `ComicsCache-docker` and give it the **Write** role.
Until then the publishing step is refused.
