import { GetServerSideProps } from 'next';
import Head from 'next/head';

interface HomeProps {
  hostname: string;
}

export default function Home({ hostname }: HomeProps) {
  return (
    <>
      <Head>
        <title>GrowPlate - Restaurant Management Platform</title>
        <meta
          name="description"
          content="Multi-tenant restaurant management platform"
        />
      </Head>

      <main className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100">
        <div className="container mx-auto px-4 py-16">
          <div className="text-center">
            <h1 className="text-4xl font-bold text-gray-900 mb-4">
              Welcome to GrowPlate
            </h1>
            <p className="text-xl text-gray-600 mb-8">
              Multi-tenant restaurant management platform
            </p>
            <div className="bg-white rounded-lg shadow-lg p-6 max-w-md mx-auto">
              <h2 className="text-lg font-semibold mb-2">Development Status</h2>
              <p className="text-gray-600 mb-4">
                Hostname:{' '}
                <code className="bg-gray-100 px-2 py-1 rounded">
                  {hostname}
                </code>
              </p>
              <div className="space-y-2 text-left">
                <div className="flex items-center space-x-2">
                  <span className="w-3 h-3 bg-green-500 rounded-full"></span>
                  <span className="text-sm">
                    Next.js TypeScript setup complete
                  </span>
                </div>
                <div className="flex items-center space-x-2">
                  <span className="w-3 h-3 bg-yellow-500 rounded-full"></span>
                  <span className="text-sm">Database setup pending</span>
                </div>
                <div className="flex items-center space-x-2">
                  <span className="w-3 h-3 bg-yellow-500 rounded-full"></span>
                  <span className="text-sm">Authentication pending</span>
                </div>
                <div className="flex items-center space-x-2">
                  <span className="w-3 h-3 bg-yellow-500 rounded-full"></span>
                  <span className="text-sm">Multi-tenancy pending</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </main>
    </>
  );
}

export const getServerSideProps: GetServerSideProps = async ({ req }) => {
  return {
    props: {
      hostname: req.headers.host || 'localhost',
    },
  };
};
