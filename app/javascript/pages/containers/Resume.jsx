import { usePage } from "@inertiajs/react";

const skillLabels = {
  languages: "Languages",
  FrameWorksAndLibs: "Frameworks & Libraries",
  testing: "Testing",
  Databases: "Databases & ORMs",
  ToolsAndTech: "Tools & Technologies",
};

function Timeline({ title, entries }) {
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
        {entries.map((entry, index) => (
          <li className="timeline-item" key={`${entry.title}-${index}`}>
            <h4 className="h4 timeline-item-title">{entry.title}</h4>
            {entry.dates && <span>{entry.dates}</span>}
            {entry.details.map((line, i) => (
              <p className="timeline-text" key={i}>{line}</p>
            ))}
          </li>
        ))}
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
          <Timeline title="Experience" entries={resume.experience} />
          <Timeline title="Education" entries={resume.education} />
          <Skills skills={resume.skills} />
        </>
      ) : (
        <p className="timeline-text">No resume is available yet.</p>
      )}
    </article>
  );
}
