import { usePage } from "@inertiajs/react";
import { useId, useLayoutEffect, useRef, useState } from "react";

const skillLabels = {
  languages: "Languages",
  FrameWorksAndLibs: "Frameworks & Libraries",
  testing: "Testing",
  Databases: "Databases & ORMs",
  ToolsAndTech: "Tools & Technologies",
};

const previewLines = 4;

function ExperienceBullets({ lines }) {
  const id = useId();
  const content = useRef(null);
  const [expanded, setExpanded] = useState(false);
  const [overflows, setOverflows] = useState(false);

  useLayoutEffect(() => {
    // Observe the unclipped text so wrapping and font changes update the toggle.
    const observer = new ResizeObserver(([{ target, contentRect }]) => {
      const lineHeight = parseFloat(getComputedStyle(target).lineHeight);
      setOverflows(contentRect.height > lineHeight * previewLines + 1);
    });
    observer.observe(content.current);
    return () => observer.disconnect();
  }, []);

  return (
    <>
      <div
        id={id}
        className="timeline-text experience-bullets"
        style={{ maxHeight: overflows && !expanded ? `${previewLines}lh` : undefined }}
      >
        <div ref={content}>
          {lines.map((line, index) => <p key={index}>{line}</p>)}
        </div>
      </div>
      {overflows && (
        <button
          type="button"
          className="experience-toggle"
          aria-controls={id}
          aria-expanded={expanded}
          onClick={() => setExpanded(value => !value)}
        >
          {expanded ? "Show less" : "Show more"}
          <ion-icon name={expanded ? "chevron-up-outline" : "chevron-down-outline"} aria-hidden="true" />
        </button>
      )}
    </>
  );
}

function Timeline({ title, entries, collapsible = false }) {
  if (!entries?.length) return null;

  return (
    <section className="timeline">
      <div className="title-wrapper">
        <div className="icon-box">
          <ion-icon name="book-outline"></ion-icon>
        </div>
        <h3 className="h3">{title}</h3>
      </div>
      <ol className="timeline-list">
        {entries.map((entry, index) => {
          const firstBullet = collapsible ? entry.details.findIndex(line => /^\s*[●•▪–-]/.test(line)) : -1;
          const heading = firstBullet < 0 ? entry.details : entry.details.slice(0, firstBullet);

          return (
            <li className="timeline-item" key={`${entry.title}-${index}`}>
              <h4 className="h4 timeline-item-title">{entry.title}</h4>
              {entry.dates && <span>{entry.dates}</span>}
              {heading.map((line, i) => (
                <p className="timeline-text" key={i}>{line}</p>
              ))}
              {firstBullet >= 0 && <ExperienceBullets lines={entry.details.slice(firstBullet)} />}
            </li>
          );
        })}
      </ol>
    </section>
  );
}

function Skills({ skills }) {
  // Earlier uploads stored the entire skills section as an array of lines.
  const groups = Array.isArray(skills)
    ? [[null, skills]]
    : Object.entries(skillLabels).map(([key, label]) => [label, skills?.[key]]);
  const visible = groups.filter(([, items]) => items?.length);
  if (!visible.length) return null;

  return (
    <section className="skill">
      <h3 className="h3 skills-title">Technical Skills</h3>
      <div className="skills-list content-card">
        {visible.map(([label, items]) => (
          <div className="skill-category skills-item" key={label ?? "skills"}>
            {label && <h4 className="h4">{label}</h4>}
            <p className="skill-items">{items.join(label ? ", " : " ")}</p>
          </div>
        ))}
      </div>
    </section>
  );
}

export default function Resume() {
  const { resume, fileURL } = usePage().props;

  return (
    <article className="resume active" data-page="resume">
      <header className="resume-header">
        <h2 className="h2 article-title">Resume</h2>
        {fileURL && (
          <a href={fileURL} download="resume.pdf" className="form-btn" aria-label="Download resume PDF">
            <ion-icon name="download-outline"></ion-icon>
          </a>
        )}
      </header>
      {resume ? (
        <>
          <Timeline title="Experience" entries={resume.experience} collapsible />
          <Timeline title="Education" entries={resume.education} />
          <Skills skills={resume.skills} />
        </>
      ) : (
        <p className="timeline-text">No resume is available yet.</p>
      )}
    </article>
  );
}
