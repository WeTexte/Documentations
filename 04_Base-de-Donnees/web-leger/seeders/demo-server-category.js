module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.bulkInsert('server_category', [
      {
        id: 1,
        name: 'Gaming',
      },
      {
        id: 2,
        name: 'Development',
      },
      {
        id: 3,
        name: 'Community',
      },
    ]);
  },

  down: async (queryInterface, Sequelize) => {
    return queryInterface.bulkDelete('server_category', null, {});
  },
};
