import { Typography } from '@mui/material';
import AnalyticsCard from '../../AnalyticsCard';

function MyReport() {
  return (
    <AnalyticsCard title="My New Report">
      <Typography variant="h3">
        This is my custom report 🚀
      </Typography>
    </AnalyticsCard>
  );
}

export default MyReport;